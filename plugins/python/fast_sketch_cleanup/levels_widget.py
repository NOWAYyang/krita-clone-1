'''
    SPDX-FileCopyrightText: 2025 Agata Cacko <cacko.azh@gmail.com>

    This file is part of Fast Sketch Cleanup Plugin

    SPDX-License-Identifier: GPL-3.0-or-later
'''







from PyQt5.QtCore import QPointF, QRectF, pyqtSignal
from PyQt5.QtGui import QColor, QPainter, QPainterPath, QPolygonF
from PyQt5.QtWidgets import QAbstractSlider, qApp
from numpy import sqrt




class LevelsWidget(QAbstractSlider):

	lowerValue = 0.0
	upperValue = 1.0


	grabbedHandle = -1



	# widget painting constants:
	triangleWidth = 10
	triangleHeight = 15
	sliderHeight = 20
	triangleLowerBoundMargin = 2
	
	# other constants:
	closeToHandleMargin = 20
	noHandleId = -1
	lowerHandleId = 1
	upperHandleId = 2

	# updated on painting
	lowerValueHandleLocation : QPointF = QPointF()
	upperValueHandleLocation : QPointF = QPointF()
	lowerRangeEndX : int = 0
	upperRangeEndX : int = 100
	
	
	changedValues = pyqtSignal(float, float)


	def __init__(self, parent = None):
		super().__init__(parent)
		self.setMinimumHeight(30)

	def paintTriangle(self, painter, location: QPointF, width: float, height: float, color):
		triangle = QPainterPath()
		polygon = QPolygonF()
		polygon.append(QPointF(location.x() - width/2, location.y()))
		polygon.append(QPointF(location.x(), location.y() - height))
		polygon.append(QPointF(location.x() + width/2, location.y()))
		polygon.append(QPointF(location.x() - width/2, location.y()))
		
		
		
		triangle.addPolygon(polygon)
		painter.fillPath(triangle, color)


	def paintEvent(self, paintEvent):
		
		super().paintEvent(paintEvent)
		painter = QPainter(self)


		painter.setRenderHint(QPainter.Antialiasing)

		fullRect = self.rect()

		path = QPainterPath()

		
		sliderWidth = fullRect.width() - 2*self.triangleWidth
		middleVertical = (fullRect.bottom() + fullRect.top())/2
		middleHorizontal = (fullRect.right() - fullRect.left())/2
		sliderRect = QRectF(middleHorizontal - sliderWidth/2, middleVertical - self.sliderHeight/2, sliderWidth, self.sliderHeight)
		path.addRoundedRect(sliderRect, 3, 3)



		painter.fillPath(path, qApp.palette().base())

		# TODO: make universal?
		lowerValueSliderRatio = self.lowerValue
		upperValueSliderRatio = self.upperValue

		
		
		self.lowerValueHandleLocation = QPointF(middleHorizontal - sliderWidth/2 + sliderWidth*lowerValueSliderRatio, middleVertical + self.sliderHeight/2 + self.triangleLowerBoundMargin)
		self.upperValueHandleLocation = QPointF(middleHorizontal - sliderWidth/2 + sliderWidth*upperValueSliderRatio, middleVertical + self.sliderHeight/2 + self.triangleLowerBoundMargin)
		
		#qApp.palette().brightText()
		self.paintTriangle(painter, self.lowerValueHandleLocation, self.triangleWidth, self.triangleHeight, qApp.palette().text())
		self.paintTriangle(painter, self.upperValueHandleLocation, self.triangleWidth, self.triangleHeight, qApp.palette().text())

		self.lowerRangeEndX = middleHorizontal - sliderWidth/2
		self.upperRangeEndX = middleHorizontal + sliderWidth/2
		
		

	def grabClosestHandle(self, mouseLocation:QPointF):
		def distance(pointF: QPointF):
			return sqrt(pointF.x()*pointF.x() + pointF.y()*pointF.y())
		
		print(f"Looking for the closest handle to location: {mouseLocation}, handles are: {self.lowerValueHandleLocation}, {self.upperValueHandleLocation}")

		distanceToLowerHandle = distance((mouseLocation - self.lowerValueHandleLocation))
		distanceToUpperHandle = distance((mouseLocation - self.upperValueHandleLocation))


		print(f"Looking for the closest handle to location: {mouseLocation}, distances are: {distanceToLowerHandle}, {distanceToUpperHandle}")

		if (distanceToLowerHandle < self.closeToHandleMargin and distanceToUpperHandle < self.closeToHandleMargin):
			# which is closer
			if (distanceToLowerHandle < distanceToUpperHandle):
				return self.lowerHandleId
			else:
				return self.upperHandleId
		
		if (distanceToLowerHandle < self.closeToHandleMargin):
			return self.lowerHandleId
		
		if (distanceToUpperHandle < self.closeToHandleMargin):
			return self.upperHandleId
		
		print(f"Couldn't find any handle here.")
		return self.noHandleId
		

		


		
	def mousePressEvent(self, mouseEvent):
		#return super().mousePressEvent(a0)
		closestHandle = self.grabClosestHandle(mouseEvent.pos())
		if closestHandle == self.noHandleId:
			return
		self.grabbedHandle = closestHandle

	def mouseMoveEvent(self, mouseEvent):
		#return super().mouseMoveEvent(a0)
		if self.grabbedHandle != self.noHandleId:
			value = 0
			distanceFromStart = mouseEvent.pos().x() - self.lowerRangeEndX
			if distanceFromStart <= 0:
				value = 0
			else:
				# TODO: make it universal, with different range than 0-1
				value = distanceFromStart/(self.upperRangeEndX - self.lowerRangeEndX)
				if value > 1.0:
					value = 1.0
			
			if self.grabbedHandle == self.lowerHandleId:
				self.lowerValue = value
				if (self.upperValue < self.lowerValue):
					self.upperValue = value
			
			elif self.grabbedHandle == self.upperHandleId:
				self.upperValue = value
				if (self.upperValue < self.lowerValue):
					self.lowerValue = value
		
			self.repaint()



	def mouseReleaseEvent(self, mouseEvent):

		self.grabbedHandle = self.noHandleId
		self.changedValues.emit(self.lowerValue, self.upperValue)
	


