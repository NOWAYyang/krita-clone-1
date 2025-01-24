# BBD's Krita Script Starter Feb 2018
'''
    SPDX-FileCopyrightText: 2024 Agata Cacko <cacko.azh@gmail.com>

    This file is part of Fast Sketch Cleanup Plugin  for Krita

    SPDX-License-Identifier: GPL-3.0-or-later
'''

from krita import Extension

from PyQt5.QtWidgets import QDialog, QHBoxLayout, QSlider, QSpinBox, QVBoxLayout, QPushButton, QToolButton, QCheckBox, QFileDialog, QLabel, QTextEdit, QLineEdit, QWidget
from PyQt5.QtWidgets import QRadioButton, QMessageBox, QGroupBox, QFrame, QComboBox, QProgressBar, QDoubleSpinBox
from PyQt5.QtGui import QImage, QPixmap
from PyQt5.QtCore import QBuffer, QByteArray, Qt, pyqtSignal, QCoreApplication

import threading
#from threading import Thread, Lock

from os.path import isfile
import sys

import openvino as ov
import openvino.runtime.opset13 as ops

import openvino.properties.hint as hints
from PIL import Image
import numpy as np
import sys

from os.path import isfile, join
from os import listdir


#print (sys.path)
import sys
import os

sys.path.append(os.path.dirname(__file__))

import converter as conv
from interference import *
from inferenceRunner import *
from levels_widget import *

from preview_image_label import *
from preview_images_viewer import *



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
    modelFolderSettingName = "models_folder"

    margin = 40
    divisableBy = 16

    imageSampleSize = 256

    slidersRangeScaler = 1000

    executionMutex = threading.Lock()
    executionsAllowedCounter = 1

    basePath = ""

    currentInference = None

    images = None
    imagesInOrder = None
    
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


        self.imagesInOrder = [None, None, None, None]
        
        # textbox for model file with button to choose the file
        # radiobuttons to whether a new layer or save into a file
        # right now, let's assume a layer

        mainLayout = QVBoxLayout()

        self.setupModelChooserUi(mainLayout)
        self.setupDeviceToUseUi(mainLayout)
        
        
        #################
        self.setupPreviewImagesUi(mainLayout)

        #################
        self.setupPreAndPostprocessingUi(mainLayout)
        
        ##################
        self.setupAdvancedOptionsUi(mainLayout)
        self.setupBottomOfUi(mainLayout)
        

        dialog.setLayout(mainLayout)


        self.setModelsFolder(self.getDefaultFolderForModels())
        self.updateModelsCombobox()

        self.readConfigForModel(self.modelFilename)

        self.updatePreviewButtonClicked()

        dialog.open()
        dialog.finished.connect(self.dialogFinished)


    def setupModelChooserUi(self, mainLayout) -> None:
        print(f"### CWD = {os.getcwd()}")
        print(f"### file = {self.getDefaultFolderForModels()}")
        
        self.basePath = self.getDefaultFolderForModels()
        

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
        
        
        
        


        #modelFileLabel = QLabel("Choose model:")
        #mainLayout.addWidget(modelFileLabel)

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


        self.modelFilename = join(self.basePath, self.modelCombobox.currentText())


        self.modelCombobox.currentTextChanged.connect(self.modelComboboxTextChanged)
        self.modelCombobox.currentTextChanged.connect(self.updatePreviewButtonClicked)

        modelFileGroupBox = QGroupBox("Model:")
        modelFileGroupBoxLayout = QVBoxLayout()
        modelFileGroupBox.setLayout(modelFileGroupBoxLayout)

        modelFileComboboxLayout = QHBoxLayout()
        fileComboboxLabel = QLabel("File:")
        #fileComboboxLabel.setMaximumWidth(80)
        fileComboboxLabel.setFixedWidth(80)
        
        modelFileComboboxLayout.addWidget(fileComboboxLabel)
        
        modelFileComboboxLayout.addWidget(self.modelCombobox)
        modelFileGroupBoxLayout.addLayout(modelFileComboboxLayout)

        

        modelFolderLayout = QHBoxLayout()
        #modelFolderLayout.addWidget()


        self.modelFolderChooserButton = QToolButton()
        self.modelFolderChooserButton.clicked.connect(self.chooseModelFolderButtonClicked)
        self.modelFolderChooserButton.setIcon(Krita.icon("folder"))

        self.modelFolderTextbox = QLineEdit()
        self.modelFolder = Krita.readSetting(self.settingGroup, self.modelFolderSettingName, "")
        
        #self.modelFolderTextbox.setMinimumWidth(500)
        self.modelFolderTextbox.setText(self.modelFilename)
        self.modelFolderTextbox.setReadOnly(True)


        modelFolderLabel = QLabel("From folder:")
        modelFolderLabel.setFixedWidth(80)
        modelFolderSetToDefaultButton = QPushButton("Reset to default")
        modelFolderSetToDefaultButton.clicked.connect(self.folderSetToDefaultButtonClicked)
        modelFolderLayout.addWidget(modelFolderLabel)
        modelFolderLayout.addWidget(self.modelFolderTextbox)
        modelFolderLayout.addWidget(self.modelFolderChooserButton)
        modelFolderLayout.addWidget(modelFolderSetToDefaultButton)

        modelFileGroupBoxLayout.addLayout(modelFolderLayout)

        mainLayout.addWidget(modelFileGroupBox)
        #modelFileGroupBoxLayout.addWidget(self.modelCombobox)
        


        #self.addModelButton = QPushButton("Import model from file")
        #self.addModelButton.setMaximumWidth(250)
        #self.addModelButton.pressed.connect(self.addModelButtonClicked)


        #modelsLayout = QHBoxLayout()
        #modelsLayout.addWidget(self.modelCombobox)
        #modelsLayout.addWidget(self.addModelButton)

        #mainLayout.addWidget()
        #mainLayout.addWidget(self.addModelButton)
        
        #mainLayout.addLayout(modelsLayout)
        

    def setupDeviceToUseUi(self, mainLayout) -> None:

        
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

    def setupPreviewImagesUi(self, mainLayout) -> None:

        self.updatePreviewButton = QPushButton("Update Preview")
        self.updatePreviewButton.clicked.connect(self.updatePreviewButtonClicked)

        self.previewProgressBar = QProgressBar()
        self.previewProgressBar.setMaximum(0)
        self.previewProgressBar.setVisible(False)
        

        

        examplePicturesLayout = QHBoxLayout()




        self.beforePictureLabel = PreviewImageLabel()
        imageSamplePreviewLabelSize = 200
        self.beforePictureLabel.setMinimumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        self.beforePictureLabel.setMaximumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        
        #self.beforePictureLabel.setScaledContents(True)

        self.preprocessedPictureLabel = PreviewImageLabel()
        self.preprocessedPictureLabel.setMinimumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        self.preprocessedPictureLabel.setMaximumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        


        self.afterPluginPictureLabel = PreviewImageLabel()
        self.afterPluginPictureLabel.setMinimumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        self.afterPluginPictureLabel.setMaximumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)

        self.postprocessedPictureLabel = PreviewImageLabel()
        self.postprocessedPictureLabel.setMinimumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)
        self.postprocessedPictureLabel.setMaximumSize(imageSamplePreviewLabelSize, imageSamplePreviewLabelSize)

        
        
        #self.afterPictureLabel.setScaledContents(True)
        

        examplePicturesLayout.addWidget(self.beforePictureLabel)
        examplePicturesLayout.addWidget(self.preprocessedPictureLabel)
        
        
        examplePicturesLayout.addWidget(self.afterPluginPictureLabel)
        examplePicturesLayout.addWidget(self.postprocessedPictureLabel)



        
        mainLayout.addLayout(examplePicturesLayout)

        previewSamplesNumberLayout = QHBoxLayout()

        self.maxSamplesCount = 4
        self.previewSamplesNumberSlider = QSlider(Qt.Horizontal)
        self.previewSamplesNumberSlider.setRange(1, self.maxSamplesCount)
        self.previewSamplesNumberSlider.setMaximumWidth(300)

        self.previewSamplesNumberSpinBox = QSpinBox()
        self.previewSamplesNumberSpinBox.setRange(1, self.maxSamplesCount)

        previewSamplesNumberLayout.addWidget(QLabel("Number of samples (the higher it is, the bigger the sample image will be)"))
        previewSamplesNumberLayout.addWidget(self.previewSamplesNumberSlider)
        previewSamplesNumberLayout.addWidget(self.previewSamplesNumberSpinBox)

        self.previewSamplesNumberSlider.valueChanged.connect(self.previewSamplesSliderChanged)
        self.previewSamplesNumberSpinBox.valueChanged.connect(self.previewSamplesSpinBoxValueChanged)
        self.previewSamplesNumberSlider.setTickPosition(QSlider.TicksAbove)
        


        mainLayout.addWidget(self.updatePreviewButton)
        mainLayout.addWidget(self.previewProgressBar)

        mainLayout.addLayout(previewSamplesNumberLayout)

        sampleImage = self.getImageSample(self.imageSampleSize)
        samplePixmap = QPixmap(sampleImage)
        self.beforePictureLabel.setPixmap(samplePixmap)


        self.beforePictureLabel.labelClicked.connect(self.previewImageLabelClicked)
        self.preprocessedPictureLabel.labelClicked.connect(self.previewImageLabelClicked)
        self.afterPluginPictureLabel.labelClicked.connect(self.previewImageLabelClicked)
        self.postprocessedPictureLabel.labelClicked.connect(self.previewImageLabelClicked)
        


    def setupPreAndPostprocessingUi(self, mainLayout) -> None:
        self.preprocessingOptionsGroupBox = QGroupBox("Pre-processing:")
        preprocessingOptionsLayout = QVBoxLayout()
        
        self.preprocessingLevels = LevelsWidget()
        self.preprocessingLevels.changedValues.connect(self.updatePreviewButtonClicked)
        preprocessingOptionsLayout.addWidget(self.preprocessingLevels)

        
        self.preprocessingOptionsGroupBox.setLayout(preprocessingOptionsLayout)
        
        
        

        

        
        self.postprocessingOptionsGroupBox = QGroupBox("Post-processing:")
        self.postprocessingLevels = LevelsWidget()
        postprocessingOptionsLayout = QVBoxLayout()

        
        resizeInPreLayout = QHBoxLayout()
        resizeInPreLayout.addWidget(QLabel("Resize pre:"))
        self.resizeInPreSlider = QSlider()
        self.resizeInPreSlider.setOrientation(Qt.Horizontal)
        rangeScaler = self.slidersRangeScaler
        self.resizeInPreSlider.setRange(int(0.1*rangeScaler), int(4*rangeScaler)) # range * 1000
        self.resizeInPreSlider.setTickPosition(QSlider.TicksAbove)
        self.resizeInPreSlider.setTickInterval(int(rangeScaler/10))
        self.resizeInPreSlider.setValue(int(1.0*rangeScaler))
        self.resizeInPreSpinBox = QDoubleSpinBox()
        self.resizeInPreSpinBox.setRange(0.1, 4)
        self.resizeInPreSpinBox.setValue(1.0)
        self.resizeInPreSpinBox.valueChanged.connect(self.resizeInPreSpinBoxValueChanged)
        self.resizeInPreSlider.valueChanged.connect(self.resizeInPreSliderValueChanged)
        
        

        resizeInPreLayout.addWidget(self.resizeInPreSlider)
        resizeInPreLayout.addWidget(self.resizeInPreSpinBox)

        
        resizeInPostLayout = QHBoxLayout()
        resizeInPostLayout.addWidget(QLabel("Resize post:"))
        self.resizeInPostSlider = QSlider(Qt.Horizontal)
        self.resizeInPostSlider.setRange(int(1/4*rangeScaler), int(1/0.1*rangeScaler)) # range * 1000
        self.resizeInPostSlider.setTickPosition(QSlider.TicksAbove)
        self.resizeInPostSlider.setTickInterval(int(rangeScaler/10))
        self.resizeInPostSlider.setValue(int(1.0*rangeScaler))
        self.resizeInPostSlider.setDisabled(True)

        self.resizeInPostSpinBox = QDoubleSpinBox()
        self.resizeInPostSpinBox.setRange(1/4, 1/0.1)
        self.resizeInPostSpinBox.setValue(1.0)
        
        resizeInPostLayout.addWidget(self.resizeInPostSlider)
        resizeInPostLayout.addWidget(self.resizeInPostSpinBox)
        
        
        
        
        
        resizeInPostWidget = QWidget()
        resizeInPostWidget.setLayout(resizeInPostLayout)

        resizeInPreWidget = QWidget()
        resizeInPreWidget.setLayout(resizeInPreLayout)



        self.sharpenCheckbox = QCheckBox("Apply Sharpen filter")
        self.sharpenCheckbox.stateChanged.connect(self.sharpenCheckboxStateChanged)





        preprocessingOptionsLayout.addWidget(resizeInPreWidget)


        postprocessingOptionsLayout.addWidget(resizeInPostWidget)
        postprocessingOptionsLayout.addWidget(self.postprocessingLevels)
        postprocessingOptionsLayout.addWidget(self.sharpenCheckbox)



        #self.sharpenCheckbox.stateChanged.connect(self.updatePreviewButtonClicked)
        self.postprocessingLevels.changedValues.connect(self.updatePreviewButtonClicked)

        self.sharpenFactorLayout = QHBoxLayout()
        self.maxSharpenFactor = 2.0
        self.sharpenFactorSlider = QSlider(Qt.Horizontal)
        self.sharpenFactorSlider.setRange(0, int(self.slidersRangeScaler*self.maxSharpenFactor))


        self.sharpenFactorSpinBox = QDoubleSpinBox()
        self.sharpenFactorSpinBox.setRange(0.0, self.maxSharpenFactor)

        self.sharpenFactorSpinBox.setValue(1.0)
        self.sharpenFactorSlider.setValue(int(1.0*self.slidersRangeScaler))
        self.sharpenCheckbox.setChecked(False)
        self.sharpenFactorSlider.setEnabled(False)

        self.sharpenFactorSpinBox.valueChanged.connect(self.sharpenFactorSpinBoxValueChanged)
        self.sharpenFactorSlider.valueChanged.connect(self.sharpenFactorSliderValueChanged)

        self.sharpenFactorLayout.addWidget(self.sharpenFactorSlider)
        self.sharpenFactorLayout.addWidget(self.sharpenFactorSpinBox)

        postprocessingOptionsLayout.addLayout(self.sharpenFactorLayout)
        self.postprocessingOptionsGroupBox.setLayout(postprocessingOptionsLayout)
        
        
        mainLayout.addWidget(self.preprocessingOptionsGroupBox)
        mainLayout.addWidget(self.postprocessingOptionsGroupBox)

    def setupAdvancedOptionsUi(self, mainLayout) -> None:
        self.advancedOptionsGroupBox = QGroupBox("Advanced options:")
        advancedOptionsLayout = QHBoxLayout()
        
        
        advancedOptionsLayout.addWidget(self.invertCheckbox)
        #advancedOptionsLayout.addWidget(self.doubleRunCheckbox)

        self.advancedOptionsGroupBox.setLayout(advancedOptionsLayout)
        mainLayout.addWidget(self.advancedOptionsGroupBox)


    def setupBottomOfUi(self, mainLayout) -> None:
        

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


    def action_triggered(self) -> None:
        
        self.createDialog()
        with self.executionMutex:
            self.executionsAllowedCounter = 1
        #pass  # your active code goes here.

    def previewSamplesSliderChanged(self, value):
        if self.previewSamplesNumberSpinBox.value() != value:
            self.previewSamplesNumberSpinBox.setValue(value)
            #self.updatePreviewButtonClicked()
        

    def previewSamplesSpinBoxValueChanged(self, value):
        if self.previewSamplesNumberSlider.value() != value:
            self.previewSamplesNumberSlider.setValue(value)
            #self.updatePreviewButtonClicked()

    def sharpenCheckboxStateChanged(self, state):
        if self.sharpenCheckbox.isChecked():
            #self.sharpenFactorLayout.setEnabled(True)
            self.sharpenFactorSlider.setEnabled(True)
            self.sharpenFactorSpinBox.setEnabled(True)
        else:
            #self.sharpenFactorLayout.setEnabled(False)
            self.sharpenFactorSlider.setEnabled(False)
            self.sharpenFactorSpinBox.setEnabled(False)

    def sharpenFactorSpinBoxValueChanged(self, value):
        if self.sharpenFactorSlider.value() != value*self.slidersRangeScaler:
            self.sharpenFactorSlider.setValue(int(value*self.slidersRangeScaler))

    def sharpenFactorSliderValueChanged(self, value):
        if self.sharpenFactorSpinBox.value()*self.slidersRangeScaler != value:
            self.sharpenFactorSpinBox.setValue(value/self.slidersRangeScaler)

    def previewImageLabelClicked(self):
        print(f"previewImageLabelClicked")
        if (self.images == None):
            return
        print(f"Images count: {len(self.images)}")
        dialog = PreviewImagesViewer(self.imagesInOrder)
        dialog.exec()
        print(f"In theory, opened!")
        

    def addModelButtonClicked(self):
        #fileDialog = QFileDialog()
        filenames = QFileDialog.getOpenFileNames(None, "Select model file...", None, "XML model files: (*.xml)")
        print(f"Filenames = {filenames}")

    def updateModelsCombobox(self) -> None:
        print(f"METHOD: updateModelsCombobox (based on {self.basePath})")
        print(f"### base path = {self.basePath}")
        self.modelCombobox.clear()
        for f in sorted(listdir(self.basePath)):
            print(f"### file to consider: {f}, or {join(self.basePath, f)} ({isfile(join(self.basePath, f))})")
            if f.endswith(".xml") and isfile(join(self.basePath, f)):
                self.modelCombobox.addItem(f)
        
        lastUsedModel = Krita.readSetting(self.settingGroup, self.modelSettingName, "")
        print(f"LAST USED MODEL: {lastUsedModel} ({join(self.basePath, lastUsedModel)}) ({isfile(join(self.basePath, lastUsedModel))})")
        #lastUsedModelBase = os.path.basename(lastUsedModel)
        if (isfile(join(self.basePath, lastUsedModel))):
            self.modelCombobox.setCurrentText(lastUsedModel)
        else:
            self.modelCombobox.setCurrentIndex(0)


    def setModelsFolder(self, folderPath) -> None:
        print(f"METHOD: setModelsFolder")
        self.modelFolderTextbox.setText(folderPath)
        self.basePath = folderPath
        self.updateModelsCombobox()


    def chooseModelFolderButtonClicked(self):
        #filenames = QFileDialog.getOpenFileNames(None, "Select model file...", None, "XML model files: (*.xml)")
        currentFolder = self.modelFolderTextbox.text()
        folder = QFileDialog.getExistingDirectory(None, "Open Directory", currentFolder, QFileDialog.ShowDirsOnly | QFileDialog.DontResolveSymlinks)
        #print(f"Filenames = {filenames}")
        self.setModelsFolder(folder + "/")


    def getDefaultFolderForModels(self) -> str:
        return os.path.dirname(os.path.realpath(__file__))

    def folderSetToDefaultButtonClicked(self):
        self.setModelsFolder(self.getDefaultFolderForModels())

    def invertCheckboxChanged(self, value) -> None:
        self.invert = self.invertCheckbox.isChecked()
        Krita.writeSetting(self.settingGroup, self.invertSettingName, "true" if self.invert else "false")
        #self.updatePreviewButtonClicked()
        
    #def doubleRunCheckboxChanged(self, value):
    #    self.doubleRun = value
    #    Krita.writeSetting(self.settingGroup, self.doubleRunSettingName, "true" if self.doubleRun else "false")

    def resizeInPreSpinBoxValueChanged(self, value: float) -> None:
        if (value != self.resizeInPreSlider.value()):
            self.resizeInPreSlider.setValue(int(value*self.slidersRangeScaler))
            trueValue = value
            self.resizeInPostSlider.setValue(int(1/trueValue*self.slidersRangeScaler))
            self.resizeInPostSpinBox.setValue(1/trueValue)
            #self.updatePreviewButtonClicked()
            
    
    def resizeInPreSliderValueChanged(self, value: int) -> None:
        if (value != self.resizeInPreSpinBox.value()):
            trueValue = (float(value)/self.slidersRangeScaler)
            self.resizeInPreSpinBox.setValue(trueValue)
            self.resizeInPostSlider.setValue(int(1/trueValue*self.slidersRangeScaler))
            self.resizeInPostSpinBox.setValue(1/trueValue)
            #self.updatePreviewButtonClicked()


    def chooseModelFileButtonClicked(self, value) -> None:
        return 
    
        fileDialog = QFileDialog(caption="Choose model file...", filter="*.xml")
        self.modelFilename = fileDialog.getOpenFileName(caption="Choose model file...", filter="*.xml")[0]
        self.modelFileFilenameTextbox.setText(self.modelFilename)
        Krita.writeSetting(self.settingGroup, self.modelSettingName, self.modelFilename)

        self.readConfigForModel(self.modelFilename)
        

    def modelComboboxTextChanged(self, text):
        print(f"METHOD: modelComboboxTextChanged")
        print(f"Current combobox text = {text} or {self.modelCombobox.currentText()} and the number of items is {self.modelCombobox.count()}")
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
        print(f"~~~~~# numbers = {x} {y} {w} {h}")

        sampleImage = currentDoc.projection(x, y, w, h)
        #sampleImage.save("pre-preprocessing_1.png")
        return sampleImage

    def applyLevels(self, numpyInput: np.ndarray, lowerValue: float, upperValue: float) ->  np.ndarray:
        print(f"Applying Levels: {lowerValue}, {upperValue}")
        if lowerValue == 0.0 and upperValue == 1.0:
            return numpyInput

        #return numpyInput*(upperValue - lowerValue) + lowerValue
        return np.clip((numpyInput - lowerValue)/(upperValue - lowerValue), 0.0, 1.0)

    def applySharpen(self, numpyInput: np.ndarray, factor) -> np.ndarray:
        try:
            
            matrix = [[0.0, -2.0, 0.0], [-2.0, 10.0, -2.0], [0.0, -2.0, 0.0]]
            identity = [[0.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.0, 0.0, 0.0]]
            matrixFinal = np.array(matrix)
            identityFinal = np.array(identity)
            if (factor < 1.0):
                matrixFinal = factor*matrixFinal + (1 - factor)*(identityFinal)
            else:
                matrixFinal = factor*matrixFinal
            matrixFinal = matrixFinal.astype(numpyInput.dtype)
            matrixFinal = matrixFinal.reshape((1, 1, 3, 3))

            data = ops.parameter(numpyInput.shape, ov.Type.f32)
            filter = ops.parameter(matrixFinal.shape, ov.Type.f32)
            convolution = ops.convolution(data, filter, [1, 1], [1, 1], [1, 1], [1, 1])
            
            result = ops.result(convolution)
            sharpenModel = ov.Model([result], [data, filter], "Sharpen Filter")

            compiledSharpenModel = ov.compile_model(sharpenModel)
            resultMatrixDict = compiledSharpenModel([numpyInput, matrixFinal])
            resultMatrix = resultMatrixDict[0]
            print(f"@@@@@@@@@@@@@@@@@@ Result matrix = {resultMatrix.shape}")
            numpyInput = np.clip(resultMatrix, 0.0, 1.0)
            return numpyInput
            

            #convolution()
            
            #np.convolve2d()
        except Exception as e:
            print(f"@@@@@@@@@@@@@@@@@@ Exception during creating sharpen: {e}", file=sys.stderr)
        
        return numpyInput
        
    def applyPreProcessingNumpy(self, numpyInput: np.ndarray) -> np.ndarray:
        
        print(f"Applying levels in preprocessing")
        #pil1 = conv.convertNumpyToPillow(numpyInput)
        #pil1.save("preprocessing_1.png")
        numpyInput = self.applyLevels(numpyInput, self.preprocessingLevels.lowerValue, self.preprocessingLevels.upperValue)
        #pil2 = conv.convertNumpyToPillow(numpyInput)
        #pil2.save("preprocessing_2.png")

        print(f"Shape of the data is now: {numpyInput.shape}")
        scale = self.resizeInPreSpinBox.value()
        if  scale != 1.0:
            pillowImage = conv.convertNumpyToPillow(numpyInput)
            pillowWidth = pillowImage.width
            pillowHeight = pillowImage.height
            
            pillowImage = pillowImage.resize(size=(int(pillowWidth*scale), int(pillowHeight*scale)), resample=Image.BICUBIC)
            numpyInput = conv.convertPillowToNumpy(pillowImage)

            #pil3 = conv.convertNumpyToPillow(numpyInput)
            #pil3.save("preprocessing_3.png")


            #print(f"Image was loaded as: {pillowImage}")

        

        if (self.invert):
            numpyInput = conv.invert(numpyInput)
            #pil4 = conv.convertNumpyToPillow(numpyInput)
            #pil4.save("preprocessing_4.png")

            
        #pil5 = conv.convertNumpyToPillow(numpyInput)
        #pil5.save("preprocessing_5.png")

        return numpyInput
    


    def applyPostProcessingNumpy(self, numpyInput: np.ndarray) -> np.ndarray:
        if (self.invert):
            numpyInput = conv.invert(numpyInput)

        scale = self.resizeInPreSpinBox.value() # the other is just for display, let's say
        if  scale != 1.0:
            scale = 1/scale
            pillowImage = conv.convertNumpyToPillow(numpyInput)
            
            pillowWidth = pillowImage.width
            pillowHeight = pillowImage.height
            
            pillowImage = pillowImage.resize(size=(int(pillowWidth*scale), int(pillowHeight*scale)), resample=Image.BICUBIC)
            numpyInput = conv.convertPillowToNumpy(pillowImage)


        print(f"Applying levels in postprocessing")
        numpyInput = self.applyLevels(numpyInput, self.postprocessingLevels.lowerValue, self.postprocessingLevels.upperValue)

        
        if (self.sharpenCheckbox.isChecked()):
            factor = self.sharpenFactorSpinBox.value()
            numpyInput = self.applySharpen(numpyInput, factor)


        
        return numpyInput



    def uninvertIfNeeded(self, numpyArray):
        if self.invert:
            return conv.invert(numpyArray)
        return numpyArray
    

    

    def updatePreviewButtonClicked(self) -> None:
        print(f"~~~~~~~~~~~~~~~~~~~~~~ UPDATE PREVIEW BUTTON ~~~~~~~~~~~~~~~~~~~~~")
        if (self.modelCombobox.currentText() == ""):
            return

        self.updatePreviewButton.setVisible(False)
        self.previewProgressBar.setVisible(True)
        QCoreApplication.processEvents()
        scale = self.resizeInPreSpinBox.value()
        sample : QImage = self.getImageSample(int(self.imageSampleSize/scale))
        self.beforePictureLabel.setPixmap(QPixmap(sample))
        self.images = [sample]
        self.imagesInOrder[0] = sample
        print(f"Images count after adding aprep: {len(self.images)}")
        #sample.save("")

        #checkpointNumpy = conv.convertPillowToNumpy(sample)
        #checkpointPillow = conv.convertNumpyToPillow(checkpointNumpy)
        #checkpointPillow.save("pre_preprocessing_2.png")
        
        
        
        print(f"Sample size before converting: {sample.width()} {sample.height()}")
        numpyArrayResponse = conv.convertQImageToNumpy(sample)

        #checkpoint

        numpyArray = numpyArrayResponse[0]
        print(f"Numpy array after everything [updatePreviewButtonClicked]: {numpyArrayResponse[0].shape} {numpyArrayResponse[1]} {numpyArrayResponse[2]}")
        #print(f"Type of numpyArray: {type(numpyArray)}")
        

        # get model
        model = self.getModel()
        self.infer_request_for_preview = model.create_infer_request()
    
        numpyArray = self.applyPreProcessingNumpy(numpyArray)
        afterPreProcessing = conv.convertNumpyToQImage(self.uninvertIfNeeded(numpyArray.copy()))
        self.images.append(afterPreProcessing)
        self.imagesInOrder[1] = afterPreProcessing
        print(f"Images count after adding aprep: {len(self.images)}")
        self.preprocessedPictureLabel.setPixmap(QPixmap(afterPreProcessing))


        # compiled_model.input().get_shape()
        
        print(f"Element type = {model.input().get_element_type().to_dtype()}")
        numpyArray = numpyArray.astype(model.input().get_element_type().to_dtype())
        numpyArray = conv.clipOrExtendToSize(numpyArray, model.input().get_shape())

        input_tensor = ov.Tensor(array=numpyArray)
        self.infer_request_for_preview.set_input_tensor(input_tensor)
        self.infer_request_for_preview.set_callback(self.previewSampleInferRequestCallback, False)
        #self.infer_request_for_preview.set_callback(callback, None)
        
        
        self.infer_request_for_preview.start_async()
        print(f"~~~~~~~~~~~~~~~~~~~~~~ UPDATE PREVIEW BUTTON (end of the first call) ~~~~~~~~~~~~~~~~~~~~~  {len(self.images)}")


    def previewSampleInferRequestCallback(self, infer_request : ov.runtime.InferRequest) -> None:
        print(f"~~~~~~~~~~~~~~~~~~~~~~ UPDATE PREVIEW BUTTON CALLBACK ~~~~~~~~~~~~~~~~~~~~~ {len(self.images)}")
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

            afterJustPlugin = conv.convertNumpyToQImage(self.uninvertIfNeeded(outputBuffer))
            self.afterPluginPictureLabel.setPixmap(QPixmap(afterJustPlugin))
            self.images.append(afterJustPlugin)
            self.imagesInOrder[2] = afterJustPlugin
            print(f"Images count after adding ajp: {len(self.images)}")

            outputBuffer = self.applyPostProcessingNumpy(outputBuffer)
            print(f"GOT TO THE CALLBACK! (4)", file=sys.stderr)
            outputBuffer = conv.convertOutputToRGBANumpy(outputBuffer)
            print(f"GOT TO THE CALLBACK! (5)", file=sys.stderr)
            preview = conv.convertNumpyToQImage(outputBuffer)

            print(f"The preview image = {preview.width} {preview.height()}", file=sys.stderr)
            self.postprocessedPictureLabel.setPixmap(QPixmap(preview))
            self.images.append(preview)
            self.imagesInOrder[3] = preview
            print(f"Images count after adding preview: {len(self.images)}")
            
            
        except Exception as e:
            print(f"Exception {e}")
        
        self.previewProgressBar.setVisible(False)
        self.updatePreviewButton.setVisible(True)

        print(f"~~~~~~~~~~~~~~~~~~~~~~ UPDATE PREVIEW BUTTON: END after callback ~~~~~~~~~~~~~~~~~~~~~  {len(self.images)}")
        










    def convertKritaImageToNumpy(self):
        application = Krita.instance()
        currentDoc = application.activeDocument()
        currentDoc.refreshProjection()

        width = conv.ensureSizeDivisableBy(currentDoc.width(), self.divisableBy)
        height = conv.ensureSizeDivisableBy(currentDoc.height(), self.divisableBy)

        projection = currentDoc.projection(0, 0, width, height) # that's QImage
        print(currentDoc.name())

        return conv.convertQImageToNumpy(projection)

        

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
        data = conv.extendToBeDivisable(data, self.divisableBy)
        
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
        print(f"What is the shape: {outputData.shape}, {width}, {height}")
        outputData = self.applyPostProcessingNumpy(outputData)
        print(f"What is the shape after post-processing: {outputData.shape}, {width}, {height}")
        self.convertOutputToKritaLayer(outputData, outputData.shape[3], outputData.shape[2])
        self.currentInference = None
        self.dialog.close()


    def dialogFinished(self):
        print(f"############## CLOSE EVENT ##############")
        if self.currentInference is not None:
            self.currentInference.cancelAllInference()
            self.currentInference = None

