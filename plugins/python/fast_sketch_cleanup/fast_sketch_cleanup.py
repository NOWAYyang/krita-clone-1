# BBD's Krita Script Starter Feb 2018
'''
    SPDX-FileCopyrightText: 2024 Agata Cacko <cacko.azh@gmail.com>

    This file is part of Fast Sketch Cleanup Plugin  for Krita

    SPDX-License-Identifier: GPL-3.0-or-later
'''


from numpy.core.umath import ndarray
from krita import Extension

from PyQt5.QtWidgets import QDialog, QHBoxLayout, QSlider, QSpinBox, QVBoxLayout, QPushButton, QToolButton, QCheckBox, QFileDialog, QLabel, QTextEdit, QLineEdit
from PyQt5.QtWidgets import QRadioButton, QMessageBox, QGroupBox, QFrame, QComboBox, QProgressBar
from PyQt5.QtGui import QImage, QPixmap
from PyQt5.QtCore import QBuffer, QByteArray, Qt, pyqtSignal, QCoreApplication

import threading
#from threading import Thread, Lock

from os.path import isfile
import sys

import openvino as ov

import openvino.properties.hint as hints
from PIL import Image
import numpy as np
import sys

from os.path import isfile, join
from os import listdir





print (sys.path)
import sys
import os

sys.path.append(os.path.dirname(__file__))

import converter as conv
from interference import *
from inferenceRunner import *
from levels_widget import *

EXTENSION_ID = 'pykrita_fast_sketch_cleanup'
MENU_ENTRY = 'Fast Sketch Cleanup'


def callback(inferRequest):
    print(f"Invoke the callable!")

class FastSketchCleanup(Extension):

    executeButton : QPushButton = None
    invert : bool = False
    modelFilename : str = ""
    dialog : QDialog = None
    
    settingGroup = "fast_sketch_cleanup_plugin"
    modelSettingName = "last_model"
    doubleRunSettingName = "double_run"
    invertSettingName = "invert"
    deviceSettingName = "device"

    margin = 40
    divisableBy = 16

    imageSampleSize = 256

    executionMutex = threading.Lock()
    executionsAllowedCounter = 1

    basePath = ""

    currentInference = None

    
    
    _parent : None
    
    

    def __init__(self, parent):
        # Always initialise the superclass.
        # This is necessary to create the underlying C++ object
        super().__init__(parent)
        self._parent = parent
        self.executionMutex = threading.Lock()

    def setup(self):
        pass

    def createActions(self, window):
        action = window.createAction(EXTENSION_ID, MENU_ENTRY, "tools/scripts")
        # parameter 1 = the name that Krita uses to identify the action
        # parameter 2 = the text to be added to the menu entry for this script
        # parameter 3 = location of menu entry
        action.triggered.connect(self.action_triggered)

    def createDialog(self):
        dialog = QDialog()
        self.dialog = dialog
        
        # textbox for model file with button to choose the file
        # radiobuttons to whether a new layer or save into a file
        # right now, let's assume a layer

        mainLayout = QVBoxLayout()


        print(f"### CWD = {os.getcwd()}")
        print(f"### file = {os.path.dirname(os.path.realpath(__file__))}")
        
        self.basePath = os.path.dirname(os.path.realpath(__file__))
        

        self.executeButton = QPushButton("Run")
        
        self.executeButton.clicked.connect(self.updateGuiAndRun)
        
        self.invert = Krita.readSetting(self.settingGroup, self.invertSettingName, "false") == "true"
        self.invertCheckbox = QCheckBox("Invert input and output")
        self.invertCheckbox.stateChanged.connect(self.invertCheckboxChanged)
        self.invertCheckbox.setChecked(self.invert)
        self.invertCheckbox.stateChanged.connect(self.updatePreviewButtonClicked)
        
        #self.doubleRun = Krita.readSetting(self.settingGroup, self.doubleRunSettingName, "true") == "true"
        #self.doubleRunCheckbox = QCheckBox("Run twice through the model")
        #self.doubleRunCheckbox.setChecked(self.doubleRun)
        #self.doubleRunCheckbox.stateChanged.connect(self.doubleRunCheckboxChanged)
        
        
        
        


        modelFileLabel = QLabel("Choose model file:")
        mainLayout.addWidget(modelFileLabel)

        #fileButtonLayout = QHBoxLayout()
        
        #self.modelFileChooserButton = QToolButton()
        #self.modelFileChooserButton.clicked.connect(self.chooseModelFileButtonClicked)

        #self.modelFileFilenameTextbox = QLineEdit()
        #self.modelFilename = Krita.readSetting(self.settingGroup, self.modelSettingName, "")
        
        #self.modelFileFilenameTextbox.setMinimumWidth(500)
        #self.modelFileFilenameTextbox.setText(self.modelFilename)
        #self.modelFileFilenameTextbox.setReadOnly(True)


        #fileButtonLayout.addWidget(self.modelFileFilenameTextbox)
        #fileButtonLayout.addWidget(self.modelFileChooserButton)

        #mainLayout.addLayout(fileButtonLayout)
        
        self.modelCombobox = QComboBox()

        print(f"### base path = {self.basePath}")
        for f in sorted(listdir(self.basePath)):
            print(f"### file to consider: {f}, or {join(self.basePath, f)} ({isfile(join(self.basePath, f))})")
            if f.endswith(".xml") and isfile(join(self.basePath, f)):
                self.modelCombobox.addItem(f)
        
        lastUsedModel = Krita.readSetting(self.settingGroup, self.modelSettingName, "")
        lastUsedModelBase = os.path.basename(lastUsedModel)
        if (isfile(join(self.basePath, lastUsedModel))):
            self.modelCombobox.setCurrentText(lastUsedModel)

        self.modelFilename = join(self.basePath, self.modelCombobox.currentText())


        self.modelCombobox.currentTextChanged.connect(self.modelComboboxTextChanged)
        self.modelCombobox.currentTextChanged.connect(self.updatePreviewButtonClicked)

        mainLayout.addWidget(self.modelCombobox)
        
        #deviceLabel = QLabel("Device to use:")
        self.device = Krita.readSetting(self.settingGroup, self.deviceSettingName, "CPU")
        
        #mainLayout.addWidget(deviceLabel)


        self.deviceGroupBox = QGroupBox("Device to use:")

        self.cpuRadioButton = QRadioButton("CPU")
        self.npuRadioButton = QRadioButton("NPU")
        self.gpuRadioButton = QRadioButton("GPU")
        
        
        if self.device == "CPU":
            self.cpuRadioButton.setChecked(True)
        elif self.device == "NPU":
            self.npuRadioButton.setChecked(True)
        else:
            self.gpuRadioButton.setChecked(True)
        
        self.cpuRadioButton.toggled.connect(self.deviceRadioButtonChanged)
        self.npuRadioButton.toggled.connect(self.deviceRadioButtonChanged)
        self.gpuRadioButton.toggled.connect(self.deviceRadioButtonChanged)

        self.cpuRadioButton.setEnabled(False)
        self.npuRadioButton.setEnabled(False)
        self.gpuRadioButton.setEnabled(False)

        for availableDevice in ov.runtime.Core().get_available_devices():
            if availableDevice == "CPU":
                self.cpuRadioButton.setEnabled(True)
            elif availableDevice == "GPU":
                self.gpuRadioButton.setEnabled(True)
            elif availableDevice == "NPU":
                self.npuRadioButton.setEnabled(True)
            

        
        
        
        radioButtonLayout = QVBoxLayout()

        
        
        radioButtonLayout.addWidget(self.cpuRadioButton)
        radioButtonLayout.addWidget(self.gpuRadioButton)
        radioButtonLayout.addWidget(self.npuRadioButton)
        
        self.deviceGroupBox.setLayout(radioButtonLayout)
        mainLayout.addWidget(self.deviceGroupBox)
        #mainLayout.addLayout(radioButtonLayout)
        

        #################

        self.updatePreviewButton = QPushButton("Update Preview")
        self.updatePreviewButton.clicked.connect(self.updatePreviewButtonClicked)

        self.previewProgressBar = QProgressBar()
        self.previewProgressBar.setMaximum(0)
        self.previewProgressBar.setVisible(False)
        

        

        examplePicturesLayout = QHBoxLayout()




        self.beforePictureLabel = QLabel()
        imageSamplePreviewLabelSize = 200
        self.beforePictureLabel.setMinimumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        self.beforePictureLabel.setMaximumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        
        #self.beforePictureLabel.setScaledContents(True)

        self.preprocessedPictureLabel = QLabel()
        self.preprocessedPictureLabel.setMinimumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        self.preprocessedPictureLabel.setMaximumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        


        self.afterPluginPictureLabel = QLabel()
        self.afterPluginPictureLabel.setMinimumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        self.afterPluginPictureLabel.setMaximumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)

        self.postprocessedPictureLabel = QLabel()
        self.postprocessedPictureLabel.setMinimumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        self.postprocessedPictureLabel.setMaximumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)

        
        
        #self.afterPictureLabel.setScaledContents(True)
        

        examplePicturesLayout.addWidget(self.beforePictureLabel)
        examplePicturesLayout.addWidget(self.preprocessedPictureLabel)
        
        
        examplePicturesLayout.addWidget(self.afterPluginPictureLabel)
        examplePicturesLayout.addWidget(self.postprocessedPictureLabel)



        
        mainLayout.addLayout(examplePicturesLayout)


        mainLayout.addWidget(self.updatePreviewButton)
        mainLayout.addWidget(self.previewProgressBar)

        sampleImage = self.getImageSample(self.imageSampleSize)
        samplePixmap = QPixmap(sampleImage)
        self.beforePictureLabel.setPixmap(samplePixmap)


        #################
        self.preprocessingOptionsGroupBox = QGroupBox("Pre-processing:")
        preprocessingOptionsLayout = QHBoxLayout()
        
        self.preprocessingLevels = LevelsWidget()
        self.preprocessingLevels.changedValues.connect(self.updatePreviewButtonClicked)
        preprocessingOptionsLayout.addWidget(self.preprocessingLevels)

        
        self.preprocessingOptionsGroupBox.setLayout(preprocessingOptionsLayout)
        
        
        

        

        
        self.postprocessingOptionsGroupBox = QGroupBox("Post-processing:")
        self.postprocessingLevels = LevelsWidget()
        self.sharpenCheckbox = QCheckBox("Apply Sharpen filter")
        postprocessingOptionsLayout = QVBoxLayout()
        postprocessingOptionsLayout.addWidget(self.postprocessingLevels)
        postprocessingOptionsLayout.addWidget(self.sharpenCheckbox)
        self.sharpenCheckbox.stateChanged.connect(self.updatePreviewButtonClicked)
        self.postprocessingLevels.changedValues.connect(self.updatePreviewButtonClicked)
        


        self.postprocessingOptionsGroupBox.setLayout(postprocessingOptionsLayout)
        
        
        
        mainLayout.addWidget(self.preprocessingOptionsGroupBox)
        mainLayout.addWidget(self.postprocessingOptionsGroupBox)
        
        ##################



        self.advancedOptionsGroupBox = QGroupBox("Advanced options:")
        advancedOptionsLayout = QHBoxLayout()
        
        
        advancedOptionsLayout.addWidget(self.invertCheckbox)
        #advancedOptionsLayout.addWidget(self.doubleRunCheckbox)

        self.advancedOptionsGroupBox.setLayout(advancedOptionsLayout)
        mainLayout.addWidget(self.advancedOptionsGroupBox)
        
        

        line = QFrame()
        line.setFrameShape(QFrame.HLine)
        line.setFrameShadow(QFrame.Plain)
        line.setFrameShadow(QFrame.Plain)
        
        mainLayout.addWidget(line)


        infoLabel = QLabel("(The dialog will close after converting the image)")
        infoLabel.setAlignment(Qt.AlignCenter)
        mainLayout.addWidget(infoLabel)


        self.progressBar = QProgressBar()
        self.progressBar.setVisible(False)
        mainLayout.addWidget(self.progressBar)

        mainLayout.addWidget(self.executeButton)

        dialog.setLayout(mainLayout)


        self.readConfigForModel(self.modelFilename)

        self.updatePreviewButtonClicked()

        dialog.exec()


    def action_triggered(self):
        
        self.createDialog()
        with self.executionMutex:
            self.executionsAllowedCounter = 1
        #pass  # your active code goes here.

    def invertCheckboxChanged(self, value):
        self.invert = self.invertCheckbox.isChecked()
        Krita.writeSetting(self.settingGroup, self.invertSettingName, "true" if self.invert else "false")
        
    #def doubleRunCheckboxChanged(self, value):
    #    self.doubleRun = value
    #    Krita.writeSetting(self.settingGroup, self.doubleRunSettingName, "true" if self.doubleRun else "false")

    def chooseModelFileButtonClicked(self, value):
        fileDialog = QFileDialog(caption="Choose model file...", filter="*.xml")
        self.modelFilename = fileDialog.getOpenFileName(caption="Choose model file...", filter="*.xml")[0]
        self.modelFileFilenameTextbox.setText(self.modelFilename)
        Krita.writeSetting(self.settingGroup, self.modelSettingName, self.modelFilename)

        self.readConfigForModel(self.modelFilename)
        

    def modelComboboxTextChanged(self, text):
        self.modelFilename = join(self.basePath, text)
        Krita.writeSetting(self.settingGroup, self.modelSettingName, self.modelFilename)
        self.readConfigForModel(self.modelFilename)
        print(f"### Current model file: {self.modelFilename}")


        
    def deviceRadioButtonChanged(self, value):
        if self.cpuRadioButton.isChecked():
            self.device = "CPU"
        elif self.gpuRadioButton.isChecked():
            self.device = "GPU"
        else:
            self.device = "NPU"
        Krita.writeSetting(self.settingGroup, self.deviceSettingName, self.device)
    
    def getImageSample(self, sampleSize) -> QImage:
        # get the image:
        application = Krita.instance()
        currentDoc = application.activeDocument()
        #currentDoc.refreshProjection()

        docWidth = currentDoc.width()
        docHeight = currentDoc.height()

        x = int((docWidth-sampleSize)/2)
        y = int((docHeight-sampleSize)/2)
        w = int(sampleSize)
        h = int(sampleSize)

        sampleImage = currentDoc.projection(x, y, w, h)
        return sampleImage

    def applyLevels(seld, numpyInput: ndarray, lowerValue: float, upperValue: float) ->  ndarray:
        print(f"Applying Levels: {lowerValue}, {upperValue}")
        if lowerValue == 0.0 and upperValue == 1.0:
            return numpyInput

        #return numpyInput*(upperValue - lowerValue) + lowerValue
        return np.clip((numpyInput - lowerValue)/(upperValue - lowerValue), 0.0, 1.0)


        
    def applyPreProcessingNumpy(self, numpyInput: ndarray) -> ndarray:
        
        print(f"Applying levels in preprocessing")
        numpyInput = self.applyLevels(numpyInput, self.preprocessingLevels.lowerValue, self.preprocessingLevels.upperValue)

        if (self.invert):
            numpyInput = conv.invert(numpyInput)
        return numpyInput

    def applyPostProcessingNumpy(self, numpyInput: ndarray) -> ndarray:
        if (self.invert):
            numpyInput = conv.invert(numpyInput)

        if self.sharpenCheckbox.isChecked():
            pass

        print(f"Applying levels in postprocessing")
        numpyInput = self.applyLevels(numpyInput, self.postprocessingLevels.lowerValue, self.postprocessingLevels.upperValue)
        
        return numpyInput


    def convertNumpyToQImage(self, numpyArray) -> QImage:
        channels = numpyArray.shape[2]
        preview = QImage()
        if channels == 4:
            preview = QImage(numpyArray.data, numpyArray.shape[0], numpyArray.shape[1], QImage.Format_RGBA8888)
        elif channels == 1:
            preview = QImage(numpyArray.data, numpyArray.shape[0], numpyArray.shape[1], QImage.Format_Grayscale8)
        elif (numpyArray.shape[0] == 1 and numpyArray.shape[1] == 1 and len(numpyArray.shape) == 4):
            # it means it has four dimentions, (1, 1, x, y)
            converted = numpyArray.squeeze(0)
            converted = converted.squeeze(0)
            converted = np.expand_dims(converted, axis=2)
            
            converted = converted*255
            converted = converted.astype(np.uint8)
            converted = np.clip(converted, 0, 255)
            print(f"+++ shape new = {converted.shape}")

            preview = QImage(converted.data, converted.shape[0], converted.shape[1], QImage.Format_Grayscale8)

            #print(f"after that, new is still: {new.shape}")
            #new = np.expand_dims(new, axis=2)
            #new[:, :, 1] = new[:, :, 0]
            #new[:, :, 2] = new[:, :, 0]
            #new[:, :, 3] = new[:, :, 0]

            #preview = QImage(converted.data, new.shape[0], new.shape[1], QImage.Format_RGB888)

            
            
        else:
            print(f"Number of channels: {channels}, shape = {numpyArray.shape}")

        return preview

    def uninvertIfNeeded(self, numpyArray):
        if self.invert:
            return conv.invert(numpyArray)
        return numpyArray
    

    def updatePreviewButtonClicked(self) -> None:
        self.updatePreviewButton.setVisible(False)
        self.previewProgressBar.setVisible(True)
        QCoreApplication.processEvents()

        sample : QImage = self.getImageSample(self.imageSampleSize)
        self.beforePictureLabel.setPixmap(QPixmap(sample))
        
        print(f"Sample size before converting: {sample.width()} {sample.height()}")
        numpyArrayResponse = self.convertQImageToNumpy(sample)
        numpyArray = numpyArrayResponse[0]
        print(f"Numpy array after everything [updatePreviewButtonClicked]: {numpyArrayResponse[0].shape} {numpyArrayResponse[1]} {numpyArrayResponse[2]}")
        #print(f"Type of numpyArray: {type(numpyArray)}")
        

        # get model
        model = self.getModel()
        self.infer_request_for_preview = model.create_infer_request()
    
        numpyArray = self.applyPreProcessingNumpy(numpyArray)
        afterPreProcessing = self.convertNumpyToQImage(self.uninvertIfNeeded(numpyArray.copy()))
        self.preprocessedPictureLabel.setPixmap(QPixmap(afterPreProcessing))

        

        input_tensor = ov.Tensor(array=numpyArray)
        self.infer_request_for_preview.set_input_tensor(input_tensor)
        self.infer_request_for_preview.set_callback(self.previewSampleInferRequestCallback, False)
        #self.infer_request_for_preview.set_callback(callback, None)
        
        
        self.infer_request_for_preview.start_async()


    def previewSampleInferRequestCallback(self, infer_request : ov.runtime.InferRequest) -> None:
        try:
            infer_request = self.infer_request_for_preview
            print(f"GOT TO THE CALLBACK!", file=sys.stderr)
            #infer_request.wait()
            state = infer_request.query_state()
            print(f"GOT TO THE CALLBACK! state = {state}", file=sys.stderr)
            output = infer_request.get_output_tensor()
            print(f"GOT TO THE CALLBACK! (2)", file=sys.stderr)
            outputBuffer = output.data
            print(f"GOT TO THE CALLBACK! (3)", file=sys.stderr)

            afterJustPlugin = self.convertNumpyToQImage(self.uninvertIfNeeded(outputBuffer))
            self.afterPluginPictureLabel.setPixmap(QPixmap(afterJustPlugin))

            outputBuffer = self.applyPostProcessingNumpy(outputBuffer)
            print(f"GOT TO THE CALLBACK! (4)", file=sys.stderr)
            outputBuffer = conv.convertOutputToRGBANumpy(outputBuffer)
            print(f"GOT TO THE CALLBACK! (5)", file=sys.stderr)
            preview = self.convertNumpyToQImage(outputBuffer)

            print(f"The preview image = {preview.width} {preview.height()}", file=sys.stderr)
            self.postprocessedPictureLabel.setPixmap(QPixmap(preview))
            
            
        except Exception as e:
            print(f"Exception {e}")
        
        self.previewProgressBar.setVisible(False)
        self.updatePreviewButton.setVisible(True)
        








    def _ensureDivisableBy(self, size, disiableBy) -> int:
        
        howMany : int = int(size/disiableBy)
        rest : int = int(size%disiableBy)
        print(f"#### Sizes: size: {size} howmany: {howMany} rest: {rest}")
        if rest > 0:
            howMany += 1
        print(f"#### End result: {int(howMany*disiableBy)}")
        return int(howMany*disiableBy)
        #return int((math.ceil(size - 1)/8)*8)

    def convertQImageToNumpy(self, image):
        projection = image
        width = projection.size().width()
        height = projection.size().height()
        print(f"projection.size().width(): {projection.size().width()}")
        print(f"projection.size().height(): {projection.size().height()}")
        print(f"width = {width}, height = {height}")
        bitsy1 = projection.bits()
        bitsy1.setsize(height*width)
        print(f"first ten bytes in projection: {conv.byteArrayToString(bitsy1, 10)}")

        projection = projection.convertToFormat(QImage.Format_Grayscale8)

        bitsy = projection.bits()
        bitsy.setsize(height*width)
        print("First 10 bytes in the source: ")

        response = (conv.convertImageToNumpy(bitsy, width, height, [projection.bytesPerLine(), 1, 1]), width, height)
        return response

    def convertKritaImageToNumpy(self):
        application = Krita.instance()
        currentDoc = application.activeDocument()
        currentDoc.refreshProjection()

        width = self._ensureDivisableBy(currentDoc.width(), self.divisableBy)
        height = self._ensureDivisableBy(currentDoc.height(), self.divisableBy)

        projection = currentDoc.projection(0, 0, width, height) # that's QImage
        print(currentDoc.name())

        return self.convertQImageToNumpy(projection)

        

    def convertOutputToKritaLayer(self, output, width, height):

        bytesArray = conv.convertOutputToLayerData(output)

        application = Krita.instance()
        currentDoc = application.activeDocument()

        root = currentDoc.rootNode()

        #os.path.dirname(os.path.realpath(__file__))
        layerName = f"Generated by {os.path.basename(os.path.realpath(self.modelFilename))}"
        result = currentDoc.createNode(layerName, "paintLayer")
        



        bytes = QByteArray()
        bytes.append(chr(0))
        bytes.append(chr(200))
        bytes.append(chr(0))
        bytes.append(chr(255))

        def tobytes2(n):
            return n.to_bytes(1, "big")
        def tobytearr(n):
            return QByteArray(1, tobytes2(n))

        #bytes = QByteArray(5*5*4, tobytes(180))

        
        result.setColorSpace("RGBA", "U8", "sRGB-elle-V2-srgbtrc.icc")

        #result.setPixelData(bytes, 0, 0, 5, 5)
        #result.setPixelData(bytes, 0, 0, 1, 1)


        print(f"pixels data is: " + f"{bytesArray}"[:30])
        print(f"size of the pixel data = {bytesArray.count}")
        print(f"reference pixel data:" + f"{bytes}")
        print(f"the size of the area is: {width} {height}")
        
        result.setPixelData(bytesArray, 0, 0, width, height)
        

        root.addChildNode(result, None)
        
    signalToRun = pyqtSignal()
        




    
    def updateGuiAndRun(self):
        print(f"updateGuiAndRun ???")
        self.executeButton.setVisible(False)
        self.progressBar.setVisible(True)
        
        #b : QPushButton = self.executeButton
        #b.setText("RUNNING...")
        #b.setDisabled(True)
        
        QCoreApplication.processEvents()
        self.run()
        
        
        #self.signalToRun.connect(self.run)
        #self.signalToRun.emit()

        
    def readConfigForModel(self, modelFile):
        configFile = modelFile.replace(".xml", ".yaml")
        self.readConfig(configFile)

    def readConfig(self, configFile):
        if isfile(configFile):
            with open(configFile, "r") as file:
                for line in file.readlines():
                    if line.startswith("invert: "):
                        line = line.replace("invert: ", "")
                        
                        invert = True if ("true" in line) else False
                        print(f"line = [{line}], so invert = {invert}")
                        self.invertCheckbox.setChecked(invert)
            
    def getModel(self):
        #print(f"is file? {isfile(self.modelFilename)}")


        model = None
        compiled_model = None

        ie = ov.Core()


        #print(torch.load(modelFile))
        try:
            #model = torch.load(modelFile, map_location=torch.device(device))
            print(f"model file = {self.modelFilename}")
            model = ie.read_model(model=self.modelFilename)
            if model is None:
                QMessageBox.critical(self.dialog, "The model file cannot be read", f"The model file cannot be read: {self.modelFilename}.")
                #print(f"[{threading.current_thread().ident}] Model file cannot be read, returning early, releasing the mutex. | executions number = {self.executionsAllowedCounter}", file=sys.stderr)
                
                return
            config = {hints.performance_mode: hints.PerformanceMode.LATENCY}
            compiled_model = ie.compile_model(model=model, device_name=self.device)
        except Exception as e:
            print(e)
            print("there was an exception")
        finally:
            pass
            #print("should've worked")
            #print(f"model input shape = {compiled_model.input().get_shape()}", file=sys.stderr)

        if (compiled_model is None):
            print("The model cannot be compiled.", file=sys.stderr)
            #print(f"[{threading.current_thread().ident}] Model file cannot be compiled, returning early, releasing the mutex. | executions number = {self.executionsAllowedCounter}", file=sys.stderr)
            QMessageBox.critical(self.dialog, "The model cannot be compiled", f"The model cannot be compiled to specified device: {self.device}.")
            
            return None



        compiledModelInputShape = compiled_model.input().get_shape()
        print(f"model input shape = {compiledModelInputShape}")


        return compiled_model

            




            

    def run(self):
        print(f"################ Fast Sketch Plugin: RUN ################")
        if (self.currentInference is not None):
            print(f"Inference is already running!")
            return

        compiled_model = self.getModel()
        
        compiledModelInputShape = compiled_model.input().get_shape()
        #print(f"model input shape = {compiledModelInputShape}")

        #if compiledModelInputShape[2] != data.shape[2] or compiledModelInputShape[3] != data.shape[3]:
        #    QMessageBox.critical(self.dialog, "The input shape doesn't match the expected input shape", f"The input shape: {data.shape} doesn't match the expected input shape: {compiledModelInputShape}.")
        #    print(f"[{threading.current_thread().ident}] The input shape doesn't match, returning early, releasing the mutex. | executions number = {self.executionsAllowedCounter}", file=sys.stderr)
        #    
        #    return
        #print(ov.__version__)
        #print(type(model))
        
        
        partSize = compiledModelInputShape[2]
        assert partSize == compiledModelInputShape[3], "Part size must be equal in both dimensions"

        
        (data, width, height) = self.convertKritaImageToNumpy()

        self.currentInference = InferenceRunner(self)
        
        data = self.applyPreProcessingNumpy(data)
        self.currentInference.startInference(compiled_model, data, partSize, margin=self.margin, divisableBy=self.divisableBy)
        #outputData = interference(compiled_model, data, partSize, margin=self.margin, divisableBy=self.divisableBy)
        
        
        #print(f"data was: {data.shape}, output is: {outputData.shape}, sums: {np.sum(data)}, {np.sum(outputData)}")


        #self.convertOutputToKritaLayer(outputData, width, height, self.invert)




        #print("~~~~~~~~~~~~ THE END ~~~~~~~~~~~~~~~~")
    #finally:
    #    self.dialog.close()
    #    self.executionMutex.release()

    def stepInInference(self, currentStep, allSteps):
        self.progressBar.setMaximum(allSteps)
        self.progressBar.setValue(currentStep)
        QCoreApplication.processEvents()


    def finishInference(self, outputData, width, height):
        print(f"################ Fast Sketch Plugin: FINISH ################")
        outputData = self.applyPostProcessingNumpy(outputData)
        self.convertOutputToKritaLayer(outputData, width, height)
        self.currentInference = None
        self.dialog.close()

