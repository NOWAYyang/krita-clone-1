#!/bin/python3
'''
    SPDX-FileCopyrightText: 2025 Agata Cacko <cacko.azh@gmail.com>

    This file is part of Fast Sketch Cleanup Plugin for Krita

    SPDX-License-Identifier: GPL-3.0-or-later
'''


from PyQt5.QtWidgets import QDialog, QHBoxLayout, QSlider, QSpinBox, QVBoxLayout, QPushButton, QToolButton, QCheckBox, QFileDialog, QLabel, QTextEdit, QLineEdit, QWidget
from PyQt5.QtWidgets import QRadioButton, QMessageBox, QGroupBox, QFrame, QComboBox, QProgressBar, QDoubleSpinBox
from PyQt5.QtGui import QImage, QKeyEvent, QPixmap, QCursor
from PyQt5.QtCore import QBuffer, QByteArray, QObject, Qt, pyqtSignal, QCoreApplication, QEvent

class PreviewImagesViewerEventFilter(QObject):

	keyPressedCaught = pyqtSignal(QEvent)

	def eventFilter(self, object, event):
		if event.type() == QEvent.KeyPress:
			if event.key() == Qt.Key_Left or event.key() == Qt.Key_Right:
				print(f"Event: Key Press: {event.key()}")
				self.keyPressedCaught.emit(event)
				return True

		return False


class PreviewImagesViewer(QDialog):

	mainPictureLabel : QLabel = None

	images = None
	currentIndex = 0

	eventFilter = None



	def __init__(self, images, parent = None):
		super().__init__(parent)
		self.images = images


		mainLayout = QVBoxLayout()
		self.setLayout(mainLayout)
		self.titleLabel = QLabel("Title")
		mainLayout.addWidget(self.titleLabel)
		self.titleLabel.setAlignment(Qt.AlignCenter)
		self.titleLabel.setFixedHeight(40)
		self.mainPictureLabel = QLabel()
		self.mainPictureLabel.setMinimumSize(100, 100)
		self.mainPictureLabel.setAlignment(Qt.AlignCenter)
		label : QLabel = self.mainPictureLabel
		#label.set
		#label.setScaledContents(True)

		mainLayout.addWidget(self.mainPictureLabel)
		

		buttonsBelowLayout = QHBoxLayout()
		mainLayout.addLayout(buttonsBelowLayout)

		leftButton = QPushButton("<")
		rightButton = QPushButton(">")
		
		buttonsBelowLayout.addWidget(leftButton)
		buttonsBelowLayout.addWidget(rightButton)
		
		
		leftButton.pressed.connect(self.leftButtonPressed)
		rightButton.pressed.connect(self.rightButtonPressed)

		self.titles = ["Original picture", "After pre-processing", "After the plugin", "After post-processing"]
		self.setPictureIndex(self.currentIndex)

		self.eventFilter = PreviewImagesViewerEventFilter()
		leftButton.installEventFilter(self.eventFilter)
		rightButton.installEventFilter(self.eventFilter)

		self.eventFilter.keyPressedCaught.connect(self.keyPressEvent)

		self.resize(1000, 1000)
		
		#mainLayout.installEventFilter(self.eventFilter)
		#buttonsBelowLayout.installEventFilter(self.eventFilter)
		
		
		

	
	def leftButtonPressed(self):
		self.changeThePicture(False)

	def rightButtonPressed(self):
		self.changeThePicture(True)

	def setPictureIndex(self, index: int):
		image = self.images[index]
		w = self.mainPictureLabel.width()
		h = self.mainPictureLabel.height()
		scaled = image
		if w < image.width() or h < image.height():
			scaled = image.scaled(w, h, Qt.KeepAspectRatio, Qt.FastTransformation)
		else:
			scaled = image.scaled(w, h, Qt.KeepAspectRatio)
		self.mainPictureLabel.setPixmap(QPixmap(scaled))
		print(f"$$$$ PIV: {index} {len(self.titles)} {self.titles[index]}, size of the image: {self.images[index].size()}")

		if index >= 0 and index < len(self.titles):
			self.titleLabel.setText(self.titles[index])


	def changeThePicture(self, next: bool):
		if len(self.images) == 0:
			return
		
		label : QLabel = self.mainPictureLabel
		print(f"Current index: {self.currentIndex}, next = {next}, len: {len(self.images)}")
		if next:
			self.currentIndex += 1
			print(f"Current index (1): {self.currentIndex}")
			if (self.currentIndex >= len(self.images)):
				self.currentIndex -= len(self.images)
				print(f"Current index (2): {self.currentIndex}")
		else:
			self.currentIndex -= 1

			print(f"Current index (3): {self.currentIndex}")
			if (self.currentIndex < 0):
				self.currentIndex += len(self.images)
				print(f"Current index (4): {self.currentIndex}")

		self.setPictureIndex(self.currentIndex)


	def resizeEvent(self, a0):
		self.setPictureIndex(self.currentIndex)
		return super().resizeEvent(a0)
	

	def keyPressEvent(self, event) -> None:
		print(f"Found a key event!")
		if event.key() == Qt.Key_Left:
			self.changeThePicture(False)
			return
		elif event.key() == Qt.Key_Right:
			self.changeThePicture(True)
			return
		
		super().keyPressEvent(event)

