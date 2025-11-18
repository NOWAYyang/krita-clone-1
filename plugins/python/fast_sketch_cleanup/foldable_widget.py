#!/bin/python3
'''
    SPDX-FileCopyrightText: 2025 Agata Cacko <cacko.azh@gmail.com>

    This file is part of Fast Sketch Cleanup Plugin for Krita

    SPDX-License-Identifier: GPL-3.0-or-later
'''


from math import sqrt
from PyQt5.QtWidgets import QDialog, QHBoxLayout, QVBoxLayout, QPushButton, QLabel, QWidget, QSizePolicy, qApp
from PyQt5.QtGui import QBrush, QColor, QPainter, QPainterPath, QPalette, QPen, QPixmap, QPolygonF
from PyQt5.QtCore import QObject, QPointF, QRectF, QSize, Qt, pyqtSignal, QEvent


from clickable_label import *


class FoldableWidget(QWidget):

	mainLayout : QVBoxLayout = None
	titleTextBox : ClickableLabel = None
	titleFoldableIcon : ClickableLabel = None
	contentWidget : QWidget = None

	folded : bool = False


	

	def blendColors(self, color1: QColor, color2: QColor, factor: float):
		return QColor.fromRgbF(color1.redF()*factor + color2.redF()*(1-factor), 
				color1.greenF()*factor + color2.greenF()*(1-factor),
				color1.blueF()*factor + color2.blueF()*(1-factor))
	
	def getSemiTransparentColor(self, widget: QWidget):
		color = widget.palette().color(QPalette.ColorGroup.Active, self.subtitleTextBox.foregroundRole())
		color.setAlphaF(0.7)
		return color


	def __init__(self, title : str = "", parent = None):
		super().__init__(parent)


		self.mainLayout = QVBoxLayout()

		self.titleLayout = QHBoxLayout()
		self.titleTextBox = ClickableLabel("")
		self.titleFoldableIcon = ClickableLabel()
		self.subtitleTextBox = ClickableLabel("")
		subtitlePalette = self.subtitleTextBox.palette()

		subtitlePalette.setColor(QPalette.ColorGroup.Active, self.subtitleTextBox.foregroundRole(), self.getSemiTransparentColor(self.subtitleTextBox))
		self.subtitleTextBox.setPalette(subtitlePalette)
		self.subtitleTextBox.hide()
		self.emptyWidget = ClickableLabel() # for the expanding part
		

		self.titleFoldableIcon.labelClicked.connect(self.foldUnfold)
		self.titleTextBox.labelClicked.connect(self.foldUnfold)
		self.emptyWidget.labelClicked.connect(self.foldUnfold)
		self.subtitleTextBox.labelClicked.connect(self.foldUnfold)
		self.titleFoldableIcon.setMinimumSize(QSize(30, 15))

		self.titleLayout.addWidget(self.titleFoldableIcon)
		self.titleLayout.addWidget(self.titleTextBox)
		self.titleLayout.addWidget(self.subtitleTextBox)
		
		self.titleLayout.addWidget(self.emptyWidget)
		#self.titleLayout.setSizeConstraint()
		
		self.titleTextBox.setSizePolicy(QSizePolicy.Policy.Fixed, QSizePolicy.Policy.Fixed)
		self.titleFoldableIcon.setSizePolicy(QSizePolicy.Policy.Fixed, QSizePolicy.Policy.Fixed)
		self.emptyWidget.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Fixed)


		self.contentWidget = QWidget()
		


		self.mainLayout.addLayout(self.titleLayout)
		self.mainLayout.addWidget(self.contentWidget)




		self.setLayout(self.mainLayout)
		self.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Fixed)
		self.setTitle(title)



	def setTitle(self, title: str) -> None:
		self.titleTextBox.setText(title)
	
	def setSubtitle(self, subtitle: str) -> None:
		self.subtitleTextBox.setText(subtitle)

	def setContentLayout(self, layout):
		self.contentWidget.setLayout(layout)

	
	def fold(self):
		self.contentWidget.setVisible(False)
		self.folded = True
		#print(f"fold")
		self.update()
		self.subtitleTextBox.show()
		pass

	def unfold(self):
		self.contentWidget.setVisible(True)
		self.folded = False
		#print(f"unfold")
		self.subtitleTextBox.hide()
		self.update()
		pass



	def foldUnfold(self):
		if (self.folded):
			self.unfold()
		else:
			self.fold()

	def paintTriangle(self, painter : QPainter, rect: QRectF, up: bool):
		painter.save()

		path = QPainterPath()
		poly = QPolygonF()

		#print(f"Painting the triangle up: {up}")

		if up:
			poly.append(rect.topLeft())
			poly.append(rect.topRight())
			poly.append((rect.bottomLeft() + rect.bottomRight())/2)
			poly.append(rect.topLeft())
			
		else:
			poly.append(rect.bottomLeft())
			poly.append(rect.bottomRight())
			poly.append((rect.topLeft() + rect.topRight())/2)
			poly.append(rect.bottomLeft())
			
			
		path.addPolygon(poly)

		color = self.getSemiTransparentColor(self)
		

		pen = QPen(color, 1)
		
		pen.setCosmetic(True)
		brush = QBrush(qApp.palette().text())
		painter.setRenderHint(QPainter.HighQualityAntialiasing)
		painter.setPen(pen)
		
		painter.fillPath(path, brush)
		#painter.strokePath(path, pen)
		
		
		painter.restore()



	def paintEvent(self, paintEvent):
		
		super().paintEvent(paintEvent)
		painter = QPainter(self)
		painter.save()

		try:
			#print(f"PAINTING THE WIDGET")
			path = QPainterPath()
			fullRect = self.rect()
			smallerRect = fullRect.adjusted(2, 2, -2, -2)
			path.addRoundedRect(QRectF(smallerRect), 2, 2)

			#pen = QPen(qApp.palette().text(), 1)
			#pen = QPen(qApp.palette().dark(), 1)

			pen = QPen(qApp.palette().highlight(), 1)
			#pen = QPen(qApp.palette().midlight(), 1)
			
			
			painter.strokePath(path, pen)

			#w = QWidget()
			#w.pos
			diff = self.contentWidget.pos() - self.pos()
			contentLayoutRect = self.contentWidget.rect()
			#print(f"pos: {self.pos()}, cw pos: {self.contentWidget.pos()}, diff = {diff}, rects: {fullRect}, {contentLayoutRect}")
			contentLayoutRect.translate(self.contentWidget.pos())
			contentLayoutRectSmaller = contentLayoutRect.adjusted(2, 2, -2, -2)
			path.clear()
			if not self.folded:
				#print(f"unfolded, so painting the rect {self.folded}")
				path.addRoundedRect(QRectF(contentLayoutRectSmaller), 2, 2)


			pen = QPen(qApp.palette().base(), 2)
			#pen = QPen(qApp.palette().midlight(), 2)
			
			painter.strokePath(path, pen)

			triangleSize = min(self.titleFoldableIcon.width(), self.titleFoldableIcon.height())
			triangleSize = min(triangleSize, 12)
			#print(f"Triangle size = {triangleSize} {self.titleFoldableIcon.rect()}")


			triangleRect = QRectF(0, 0, triangleSize, triangleSize*sqrt(3)/2)
			triangleRect.translate(self.titleFoldableIcon.pos().x() + (self.titleFoldableIcon.width() - triangleSize)/2, self.titleFoldableIcon.pos().y() + (self.titleFoldableIcon.height() - triangleSize)/2)
			#triangleRect.translate(10, 0) # just to have a bit of a margin
			self.paintTriangle(painter, triangleRect, self.folded)

			#print(f"Folded: [{self.folded}]: Full rect: {self.size()}, title layout rect: {self.titleLayout.sizeHint()}")


			pass

		except Exception as e:
			print(f"Exception in Foldable Widget: {e}")

		painter.restore()



