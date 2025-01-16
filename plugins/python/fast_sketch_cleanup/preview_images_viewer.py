#!/bin/python3
'''
    SPDX-FileCopyrightText: 2025 Agata Cacko <cacko.azh@gmail.com>

    This file is part of Fast Sketch Cleanup Plugin for Krita

    SPDX-License-Identifier: GPL-3.0-or-later
'''


from PyQt5.QtWidgets import QDialog, QHBoxLayout, QSlider, QSpinBox, QVBoxLayout, QPushButton, QToolButton, QCheckBox, QFileDialog, QLabel, QTextEdit, QLineEdit, QWidget
from PyQt5.QtWidgets import QRadioButton, QMessageBox, QGroupBox, QFrame, QComboBox, QProgressBar, QDoubleSpinBox
from PyQt5.QtGui import QImage, QPixmap
from PyQt5.QtCore import QBuffer, QByteArray, Qt, pyqtSignal, QCoreApplication


class PreviewImagesViewer(QDialog):

	mainPictureLabel : QLabel = None

	images = None
	currentIndex = 0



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

		if next:
			self.currentIndex += 1
			if (self.currentIndex >= len(self.images)):
				self.currentIndex -= len(self.images)
		else:
			self.currentIndex -= 1
			if (self.currentIndex < 0):
				self.currentIndex += len(self.images)

		self.setPictureIndex(self.currentIndex)


	def resizeEvent(self, a0):
		self.setPictureIndex(self.currentIndex)
		return super().resizeEvent(a0)
	
