# By Wolthera(originally)

# SPDX-License-Identifier: CC0-1.0

'''A Python based docker for quickly choosing the brushsize like
similar dockers in other drawing programs.

@package quick_settings_docker

'''

# Importing the relevant dependencies:
try:
    from PyQt6.QtCore import pyqtSlot, Qt, QPointF
    from PyQt6.QtGui import (QStandardItem, QStandardItemModel, QPainter, QPalette,
                            QPixmap, QImage, QBrush, QPen, QIcon)
    from PyQt6.QtWidgets import QWidget, QTabWidget, QListView, QVBoxLayout, QHBoxLayout, QPushButton, QInputDialog
except:
    from PyQt5.QtCore import pyqtSlot, Qt, QPointF
    from PyQt5.QtGui import (QStandardItem, QStandardItemModel, QPainter, QPalette,
                            QPixmap, QImage, QBrush, QPen, QIcon)
    from PyQt5.QtWidgets import QWidget, QTabWidget, QListView, QVBoxLayout, QHBoxLayout, QPushButton, QInputDialog
from krita import DockWidget
from builtins import i18n, Application
import os


class QuickSettingsDocker(DockWidget):
    # Init the docker

    def __init__(self):
        super(QuickSettingsDocker, self).__init__()
        # make base-widget and layout
        widget = QWidget()
        layout = QVBoxLayout()
        widget.setLayout(layout)
        self.setWindowTitle(i18n("Quick Settings Docker"))
        tabWidget = QTabWidget()
        # addon folder path
        self.dockerDirectory = os.path.dirname(os.path.abspath(__file__))

        # Preset buttons
        presetLayout = QHBoxLayout()
        self.addPresetButton = QPushButton(i18n("Add Preset"))
        presetLayout.addWidget(self.addPresetButton)
        self.addPresetButton.clicked.connect(self.addPreset)

        self.removePresetButton = QPushButton(i18n("Remove Preset"))
        presetLayout.addWidget(self.removePresetButton)
        self.removePresetButton.clicked.connect(self.removePreset)
        # add the layout for buttons to the main app
        layout.addLayout(presetLayout)

        self.brushSizeTableView = QListView()
        self.brushSizeTableView.setViewMode(QListView.ViewMode.IconMode)
        self.brushSizeTableView.setMovement(QListView.Movement.Static)
        self.brushSizeTableView.setResizeMode(QListView.ResizeMode.Adjust)
        self.brushSizeTableView.setUniformItemSizes(True)
        self.brushSizeTableView.setSelectionMode(QListView.SelectionMode.SingleSelection)

        self.brushOpacityTableView = QListView()
        self.brushOpacityTableView.setViewMode(QListView.ViewMode.IconMode)
        self.brushOpacityTableView.setMovement(QListView.Movement.Static)
        self.brushOpacityTableView.setResizeMode(QListView.ResizeMode.Adjust)
        self.brushOpacityTableView.setUniformItemSizes(True)
        self.brushOpacityTableView.setSelectionMode(QListView.SelectionMode.SingleSelection)

        self.brushFlowTableView = QListView()
        self.brushFlowTableView.setViewMode(QListView.ViewMode.IconMode)
        self.brushFlowTableView.setMovement(QListView.Movement.Static)
        self.brushFlowTableView.setResizeMode(QListView.ResizeMode.Adjust)
        self.brushFlowTableView.setUniformItemSizes(True)
        self.brushFlowTableView.setSelectionMode(QListView.SelectionMode.SingleSelection)

        tabWidget.addTab(self.brushSizeTableView, i18n("Size"))
        tabWidget.addTab(self.brushOpacityTableView, i18n("Opacity"))
        tabWidget.addTab(self.brushFlowTableView, i18n("Flow"))

        # Tab index variables
        self.sizeTabIndex = 0
        self.opacityTabIndex = 1
        self.flowTabIndex = 2
        # keep track of the selected tab
        self.currentTabIndex = self.sizeTabIndex
        tabWidget.currentChanged.connect(self.onTabChanged)

        layout.addWidget(tabWidget)
        self.setWidget(widget)  # Add the widget to the docker.

        # amount of columns in each row for all the tables.

        # We want a grid with possible options to select.  To do this,
        # we'll make a ListView widget and use a standarditemmodel for
        # the entries. The entries are filled out based on the sizes
        # and opacity lists.

        # Sizes,opacity and flow lists. The former is half-way copied from
        # ptsai, the latter is based on personal experience of useful
        # opacities.
        sizes = self.getPresetsFromFile("size")
        opacity = self.getPresetsFromFile("opacity")
        flow = self.getPresetsFromFile("flow")
        # initialize the lists to the previously saved values else use the hardcoded lists
        self.sizesList = sizes if sizes else [
            1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 14, 16,
            20, 25, 30, 35, 40, 50, 60, 70, 80, 100, 120, 160, 200, 250, 300,
            350, 400, 450, 500]
        self.opacityList = opacity if opacity else [
            1, 5, 10, 15, 20, 30, 40, 50, 60, 70, 80, 90, 100]
        self.flowList = flow if flow else [
            20, 25, 33, 50, 66, 75, 80, 90, 100]
        self.brushSizeModel = QStandardItemModel()
        self.brushOpacityModel = QStandardItemModel()
        self.brushFlowModel = QStandardItemModel()
        self.fillSizesModel()
        self.fillOpacityModel()
        self.fillFlowModel()

        # Now we're done filling out our tables, we connect the views
        # to the functions that'll change the settings.
        self.brushSizeTableView.clicked.connect(self.setBrushSize)
        self.brushOpacityTableView.clicked.connect(self.setBrushOpacity)
        self.brushFlowTableView.clicked.connect(self.setBrushFlow)

    def fillSizesModel(self):
        # First we empty the old model. We might wanna use this
        # function in the future to fill it with the brushmask of the
        # selected brush, but there's currently no API for recognising
        # changes in the current brush nor is there a way to get its
        # brushmask.
        self.brushSizeModel.clear()
        for s in range(len(self.sizesList)):
            # we're gonna iterate over our list, and make a new item
            # for each entry.  We need to disable a bunch of stuff to
            # make sure people won't do funny things to our entries.
            item = QStandardItem()
            item.setCheckable(False)
            item.setEditable(False)
            item.setDragEnabled(False)
            item.setText(str(self.sizesList[s])+" px")
            # And from here on we'll make an icon.
            brushImage = QPixmap(64, 64)
            img = QImage(64, 64, QImage.Format.Format_RGBA8888)
            circlePainter = QPainter()
            img.fill(Qt.GlobalColor.transparent)
            circlePainter.begin(img)
            brush = QBrush(Qt.BrushStyle.SolidPattern)
            brush.setColor(
                self.brushSizeTableView.palette().color(QPalette.ColorRole.Text))
            circlePainter.setBrush(brush)
            circlePainter.setPen(QPen(QBrush(Qt.GlobalColor.transparent), 0))
            brushSize = max(min(self.sizesList[s], 64), 1)
            brushSize = brushSize * 0.5
            circlePainter.drawEllipse(QPointF(32, 32), brushSize, brushSize)
            circlePainter.end()
            brushImage = QPixmap.fromImage(img)
            # now we're done with drawing the icon, so we set it on the item.
            item.setIcon(QIcon(brushImage))
            self.brushSizeModel.appendRow(item)
        self.brushSizeTableView.setModel(self.brushSizeModel)

    def fillOpacityModel(self):
        self.brushOpacityModel.clear()
        for s in range(len(self.opacityList)):
            # we're gonna iterate over our list, and make a new item
            # for each entry.
            item = QStandardItem()
            item.setCheckable(False)
            item.setEditable(False)
            item.setDragEnabled(False)
            item.setText(str(self.opacityList[s])+" %")
            brushImage = QPixmap(64, 64)
            img = QImage(64, 64, QImage.Format.Format_RGBA8888)
            circlePainter = QPainter()
            img.fill(Qt.GlobalColor.transparent)
            circlePainter.begin(img)
            brush = QBrush(Qt.BrushStyle.SolidPattern)
            brush.setColor(
                self.brushSizeTableView.palette().color(QPalette.ColorRole.Text))
            circlePainter.setBrush(brush)
            circlePainter.setPen(QPen(QBrush(Qt.GlobalColor.transparent), 0))
            circlePainter.setOpacity(float(self.opacityList[s]) / 100.0)
            circlePainter.drawEllipse(QPointF(32, 32), 32, 32)
            circlePainter.end()
            brushImage = QPixmap.fromImage(img)
            item.setIcon(QIcon(brushImage))
            # now we are done with the icon for opacity, so we set it to the item.
            self.brushOpacityModel.appendRow(item)
        self.brushOpacityTableView.setModel(self.brushOpacityModel)

    def fillFlowModel(self):
        self.brushFlowModel.clear()
        for s in range(len(self.flowList)):
            # we're gonna iterate over our list, and make a new item
            # for each entry.
            item = QStandardItem()
            item.setCheckable(False)
            item.setEditable(False)
            item.setDragEnabled(False)
            item.setText(str(self.flowList[s]) + " %")
            # Create icon canvas to create a different icon for flow using overlapping circles
            brushImage = QPixmap(64, 64)
            brushImage.fill(Qt.GlobalColor.transparent)
            painter = QPainter(brushImage)
            pen = QPen(self.brushFlowTableView.palette().color(QPalette.ColorRole.Text))
            pen.setWidth(18)
            pen.setCapStyle(Qt.PenCapStyle.RoundCap)
            painter.setPen(pen)
            # Non-linear mapping for visibility
            flow_factor = self.flowList[s] / 100.0
            # Strength of paint flow
            strength = flow_factor ** 0.7
            # Number of dabs
            steps = 7
            for i in range(steps):
                # Adjust the opacity of each dab based on its number. This makes it so that the icon
                # becomes a line which increases in opacity, which should give a good example of flow
                painter.setOpacity(strength * ((i + 1) / steps))
                # we draw the dabs close to each other to simulate a line
                painter.drawPoint(12 + i * 6, 32)
            # now we are done with the icon, so we set it to the item.
            item.setIcon(QIcon(brushImage))
            self.brushFlowModel.appendRow(item)
            painter.end()
        self.brushFlowTableView.setModel(self.brushFlowModel)

    def canvasChanged(self, canvas):
        pass

    @pyqtSlot('QModelIndex')
    def setBrushSize(self, index):
        i = index.row()
        brushSize = self.sizesList[i]
        window = Application.activeWindow()
        if window and window.views():
            window.views()[0].setBrushSize(brushSize)

    @pyqtSlot('QModelIndex')
    def setBrushOpacity(self, index):
        i = index.row()
        brushOpacity = float(self.opacityList[i]) / 100.0
        window = Application.activeWindow()
        if window and window.views():
            window.views()[0].setPaintingOpacity(brushOpacity)

    @pyqtSlot('QModelIndex')
    def setBrushFlow(self, index):
        i = index.row()
        brushFlow = float(self.flowList[i]) / 100.0
        window = Application.activeWindow()
        if window and window.views():
            window.views()[0].setPaintingFlow(brushFlow)

    def getPresetsFromFile(self,fileName):
        # Read a single CSV line from the file and return a sorted list of unique ints,
        # or None if the file doesn't exist or contains no valid ints.
        try:
            # open the file as read-only
            with open(self.dockerDirectory + "/" + fileName + ".txt", "r") as f:
                line = f.readline()
        except FileNotFoundError:
            return None
        if not line:
            return None

        parts = [p.strip() for p in line.strip().split(",") if p.strip()]
        arr = []
        for p in parts:
            try:
                val = int(p)
                if fileName == "size":
                    if val > 0 and val <= 1000:
                        arr.append(val)
                elif fileName == "opacity" or fileName == "flow":
                    if val > 0 and val <= 100:
                        arr.append(val)
                else:
                    return # return if fileName is not known

            except ValueError:
                # try to parse floats like "10.0" -> 10, otherwise ignore
                try:
                    val = int(float(p))
                    if fileName == "size":
                        if val > 0 and val <= 1000:
                            arr.append(val)
                    elif fileName == "opacity" or fileName == "flow":
                        if val > 0 and val <=100:
                            arr.append(val)
                    else:
                        return # return if fileName is not known
                except Exception:
                    print(f"Ignoring invalid preset value: {p!r}")
        if not arr:
            return None
        return sorted(set(arr))

    # Updates the current tab index to determine which list to modify based on active tab
    def onTabChanged(self, index):
        self.currentTabIndex = index

    def savePresetsToFile(self, fileName):
        # decide to which file to save to
        if self.currentTabIndex == self.sizeTabIndex:
            targetList = self.sizesList
        elif self.currentTabIndex == self.opacityTabIndex:
            targetList = self.opacityList
        elif self.currentTabIndex == self.flowTabIndex:
            targetList = self.flowList
        else:
            return
        try:
            # create the string by joining the list of values with ',' as separator
            content = ",".join(str(x) for x in sorted(set(targetList)))
            # opening the file with write permission
            with open(self.dockerDirectory +"/"+ fileName + ".txt", "w") as f:
                f.write(content)
        except Exception as e:
            print("Error saving presets to file:", e)

    def addPreset(self):
        defaultValue = 0
        minValue = 0
        step = 1
        # change max size depending on tab (1000 max for size and 100 max for flow/opacity)
        if self.currentTabIndex == self.sizeTabIndex:
            maxVal = 1000
            label = i18n("Enter brush size (px):")
            targetList = self.sizesList
            saveFile = "size"
        elif self.currentTabIndex == self.opacityTabIndex:
            maxVal = 100
            label = i18n("Enter opacity (%):")
            targetList = self.opacityList
            saveFile = "opacity"
        elif self.currentTabIndex == self.flowTabIndex:
            maxVal = 100
            label = i18n("Enter flow (%):")
            targetList = self.flowList
            saveFile = "flow"
        else:
            return

        # Ask user for a new brush size (int)
        try:
            # PyQt6
            value, ok = QInputDialog.getInt(
                self,
                i18n("Add Size"),
                label,
                defaultValue,
                minValue,
                maxVal,
                step,
                Qt.WindowType.Window,
            )
        except TypeError:
            # PyQt5
            value, ok = QInputDialog.getInt(
                self,
                i18n("Add Size"),
                label,
                defaultValue,
                minValue,
                maxVal,
                step
            )
        if not ok:
            return
        # append value to the proper list and sort it (also handle duplicates)
        value = int(value)
        if value not in targetList:
            targetList.append(value)
            targetList.sort()
        # Update UI
        if self.currentTabIndex == self.sizeTabIndex:
            self.fillSizesModel()
        elif self.currentTabIndex == self.opacityTabIndex:
            self.fillOpacityModel()
        elif self.currentTabIndex == self.flowTabIndex:
            self.fillFlowModel()
        else:
            return
        # Save list to a file to retain persistence
        if saveFile:
            self.savePresetsToFile(saveFile)

    def removePreset(self):
        defaultValue = 0
        minValue = 0
        step = 1
        # change max size depending on tab (1000 max for size and 100 max for flow/opacity)
        if self.currentTabIndex == self.sizeTabIndex:  # Size tab
            maxVal = 1000
            label = i18n("Enter brush size (px):")
            targetList = self.sizesList
            saveFile = "size"
        elif self.currentTabIndex == self.opacityTabIndex:  # Opacity tab
            maxVal = 100
            label = i18n("Enter opacity (%):")
            targetList = self.opacityList
            saveFile = "opacity"
        elif self.currentTabIndex == self.flowTabIndex:  # Flow tab
            maxVal = 100
            label = i18n("Enter flow (%):")
            targetList = self.flowList
            saveFile = "flow"
        else:
            return

         # Ask user for a brush size (int)
        try:
            # PyQt6 signature
            value, ok = QInputDialog.getInt(
                self,
                i18n("Remove Size"),
                label,
                defaultValue,
                minValue,
                maxVal,
                step,
                Qt.WindowType.Window,
            )
        except TypeError:
            # PyQt5 fallback
            value, ok = QInputDialog.getInt(
                self,
                i18n("Remove Size"),
                label,
                defaultValue,
                minValue,
                maxVal,
                step
            )
        if not ok:
            return
        # remove value from the proper list
        value = int(value)
        if value in targetList:
            targetList.remove(value)
        # Update UI
        if self.currentTabIndex == self.sizeTabIndex:
            self.fillSizesModel()
        elif self.currentTabIndex == self.opacityTabIndex:
            self.fillOpacityModel()
        elif self.currentTabIndex == self.flowTabIndex:
            self.fillFlowModel()
        # save changes to file
        if saveFile:
            self.savePresetsToFile(saveFile)
