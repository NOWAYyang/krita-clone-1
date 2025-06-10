#!/bin/python3
'''
    SPDX-FileCopyrightText: 2025 Agata Cacko <cacko.azh@gmail.com>

    This file is part of Fast Sketch Cleanup Plugin for Krita

    SPDX-License-Identifier: GPL-3.0-or-later
'''


from PyQt5.QtWidgets import QDialog, QHBoxLayout, QSlider, QSpinBox, QVBoxLayout, QPushButton, QToolButton, QCheckBox, QFileDialog, QLabel, QTextEdit, QLineEdit, QWidget
from PyQt5.QtWidgets import QRadioButton, QMessageBox, QGroupBox, QFrame, QComboBox, QProgressBar, QDoubleSpinBox
from PyQt5.QtGui import QImage, QMouseEvent, QPixmap
from PyQt5.QtCore import QBuffer, QByteArray, Qt, pyqtSignal, QCoreApplication







class ClickableLabel(QLabel):

	labelClicked : pyqtSignal = pyqtSignal(QMouseEvent)
	labelDoubleClicked : pyqtSignal = pyqtSignal()
	labelMouseMoved : pyqtSignal = pyqtSignal(QMouseEvent)
	labelMouseReleased : pyqtSignal = pyqtSignal(QMouseEvent)
	
	

	def __init__(self, parent = None):
		super().__init__(parent)


	def mousePressEvent(self, ev):
		self.labelClicked.emit(ev)
		return super().mousePressEvent(ev)

	def mouseDoubleClickEvent(self, ev):
		self.labelDoubleClicked.emit()
		return super().mouseDoubleClickEvent(ev)
	
	def mouseMoveEvent(self, ev):
		self.labelMouseMoved.emit(ev)
		return super().mouseMoveEvent(ev)
	
	def mouseReleaseEvent(self, ev):
		self.labelMouseReleased.emit(ev)
		return super().mouseReleaseEvent(ev)
