'''
    SPDX-FileCopyrightText: 2024 Agata Cacko <cacko.azh@gmail.com>

    This file is part of Fast Sketch Cleanup Plugin  for Krita

    SPDX-License-Identifier: GPL-3.0-or-later
'''


import time
import numpy as np
import sys
import openvino as ov

from PyQt5.QtCore import QTimer



class InferenceRunner:

	requests = []


	def __init__(self, owner):
		self.owner = owner


	

	def startInference(self, model: ov.CompiledModel, data, partSize, margin, divisableBy):

		print(f"################ Inference Runner: START INFERENCE ################")
		

		# we assume static model, therefore no smaller parts!
		assert partSize%divisableBy == 0, "Max size of the part must be divisable by the divisableBy, but is: {partSize}"
		

		print(f"Shape of the data = {data}")
		shape = data.shape
		outputData = np.zeros(shape)
		width = shape[2]
		height = shape[3]
		
		print(f"Element type = {model.input().get_element_type().to_dtype()}")
		data = data.astype(model.input().get_element_type().to_dtype())

		assert (width % divisableBy == 0 and height % divisableBy == 0), f"Size of data must be already divisable by the divisableBy, but is: {width} {height} (shape: {data.shape})"

		
		
		trueDataPartSize = partSize - 2*margin
		partsInData = np.ceil([width/trueDataPartSize, height/trueDataPartSize])
		requiredAdditionalMargin = partsInData*trueDataPartSize
		print(f"(1)", file=sys.stderr)
		#padded = np.pad(data, (margin, margin), 'constant', constant_values=(0, 0))
		# same additional padding in both cases
		print(f"(2), expected size: {data.shape} + ...", file=sys.stderr)
		padded = np.pad(data, ((0, 0), (0, 0), (margin, margin + int(requiredAdditionalMargin[0])), (margin, margin + int(requiredAdditionalMargin[1]))), 'constant', constant_values=(0, 0))

		print(f"(3), padded size = {padded.shape}", file=sys.stderr)
		self.outputDataPadded = np.pad(data, ((0, 0), (0, 0), (0, int(requiredAdditionalMargin[0])), (0, int(requiredAdditionalMargin[1]))), 'constant', constant_values=(0, 0))
		print(f"padded shape = {padded.shape}")
		print(f"(4)", file=sys.stderr)

		startWMargin = 0

		partsList = []

		while True: # x/width

			startHMargin = 0

			while True: # y/height

				# note: those are dimensions for padded, not true data
				# true data dimensions are +margin!

				startWData = startWMargin + margin
				startHData = startHMargin + margin

				endWMargin = startWMargin + partSize
				endHMargin = startHMargin + partSize
				
				endWData = endWMargin - margin
				endHData = endHMargin - margin

				#print(f"startWData = {startWData}, endWData = {endWData}, startHData = {startHData}, endHData = {endHData}")
				#print(f"startWMargin = {startWMargin}, endWMargin = {endWMargin}, startHMargin = {startHMargin}, endHMargin = {endHMargin}")
				
				
				#print(f"Part is = [{startWMargin}:{endWMargin}, {startHMargin}:{endHMargin}]")


				####################
				partsList.append(((startWMargin, endWMargin, startHMargin, endHMargin), 
					(margin,(partSize - margin), margin,(partSize - margin)), 
					((startWData-margin),(endWData-margin), (startHData-margin),(endHData-margin))))



				#part = padded[:, :, startWMargin:endWMargin, startHMargin:endHMargin]
				#print(f"part shape = {part.shape}")


				#print(f"Output data info is = [{(startWData - margin)}:{(endWData - margin)}, {(startHData - margin)}:{(endHData - margin)}]")

				
				
				#result = model(part)[0]
				#result = interferenceInDifferentThread(model, part)



				#print(f"Result shape is {result.shape}")

				#result2 = result[:, :, margin:(partSize - margin), margin:(partSize - margin)]
				#print(f"Result2 shape = {result2.shape}, info was: {margin}:{(partSize - margin)}, {margin}:{(partSize - margin)}")
				#outputDataSubarray = outputDataPadded[:, :, (startWData - margin):(endWData - margin), (startHData - margin):(endHData - margin)]
				#print(f"output data subarray shape = {outputDataSubarray.shape}, info was: ^")

				# NOTE: the output Data might need padding too?
				#outputDataPadded[:, :, (startWData-margin):(endWData-margin), (startHData-margin):(endHData-margin)] = result[:, :, margin:(partSize - margin), margin:(partSize - margin)]
				
				
				#print(f"Finished processing one part.")

				if endHMargin >= height + 2*margin:
					break
					
				startHMargin += trueDataPartSize

			if endWMargin >= width + 2*margin:
				break
			
			startWMargin += trueDataPartSize
		

		self.inferenceRequestsLeft = len(partsList)
		self.inferenceRequestsAllCount = len(partsList)

		self.width = width
		self.height = height

		infer_queue = ov.AsyncInferQueue(model)
		infer_queue.set_callback(self.inferenceCallback)

		print(f"Inferences to start: {len(partsList)}")

		for partInfo in partsList:
			
			part = padded[:, :, partInfo[0][0]:partInfo[0][1], partInfo[0][2]:partInfo[0][3]]

			#infer_request = model.create_infer_request()

			input_tensor = ov.Tensor(array=part)
			#infer_request.set_input_tensor(input_tensor)
			#infer_request.set_callback(self.inferenceCallback, (partInfo, infer_request))
			#self.infer_request_for_preview.set_callback(callback, None)
			
			
			#infer_request.start_async()
			#self.requests.append(infer_request)
			#infer_request.wait()

			#
			
			#print(f"part shape = {part.shape}")

			# WITH QUEUE:
			print(f"Started {partInfo}")
			infer_queue.start_async({0: input_tensor}, partInfo)


			#print(f"Output data info is = [{(startWData - margin)}:{(endWData - margin)}, {(startHData - margin)}:{(endHData - margin)}]")

			
			
			#result = model(part)[0]
			#result = interferenceInDifferentThread(model, part)



			#print(f"Result shape is {result.shape}")

			#result2 = result[:, :, margin:(partSize - margin), margin:(partSize - margin)]
			#print(f"Result2 shape = {result2.shape}, info was: {margin}:{(partSize - margin)}, {margin}:{(partSize - margin)}")
			#outputDataSubarray = outputDataPadded[:, :, (startWData - margin):(endWData - margin), (startHData - margin):(endHData - margin)]
			#print(f"output data subarray shape = {outputDataSubarray.shape}, info was: ^")

			# NOTE: the output Data might need padding too?
			#outputDataPadded[:, :, partInfo[2][0]:partInfo[2][1], partInfo[2][2]:partInfo[2][3]] = result[:, :, partInfo[1][0]:partInfo[1][1], partInfo[1][2]:partInfo[1][3]]

		self.infer_queue = infer_queue # < this is so weird, this line makes the last infer request to go through... sounds like a bug tbh???

		# shed the additional padding
		#self.width = width
		#self.height = height
		#outputData = outputDataPadded[:, :, 0:width, 0:height]

		print(f"Finished starting all inferences.")

		#self.timer = QTimer()
		#self.timer.timeout.connect(self.waitForQueue)
		#self.timer.setSingleShot(True)
		#msecs = 1000
		#self.timer.start(msecs)

		#return outputData

	def waitForQueue(self):
		print(f"Waiting for all inferences to finish...")
		self.infer_queue.wait_all()
		print(f"All inferences are supposed to be finished.")
		


	def inferenceCallback(self, i_request, request):
		
		# gather all the info together
		# call the owner to remove the manager and finish the job
		userdata = None
		print(f"Callback! {self.inferenceRequestsLeft} {request}")
		#print(f"Callback: Types: {type(self)} {type(i_request)} {type(request)}")
		#print(f"Tuple = {request[1]}")
		
		partInfo = request
		infer_request = i_request
		
		output = infer_request.get_output_tensor()
		result = output.data

		self.outputDataPadded[:, :, partInfo[2][0]:partInfo[2][1], partInfo[2][2]:partInfo[2][3]] = result[:, :, partInfo[1][0]:partInfo[1][1], partInfo[1][2]:partInfo[1][3]]


		self.inferenceRequestsLeft -= 1
		if self.inferenceRequestsLeft > 0:
			self.owner.stepInInference(self.inferenceRequestsAllCount - self.inferenceRequestsLeft, self.inferenceRequestsAllCount)
			return

		outputData = self.outputDataPadded[:, :, 0:self.width, 0:self.height]

		#self.owner.finishInference(outputData, width=self.width, height=self.height)
		# FIXME: it's a weird mixup
		self.owner.finishInference(outputData, width=self.height, height=self.width)
		
		

	def cancelAllInference(self):
		print(f"Cancelling: cancelAllInference")
		startBefore = time.time()
		for infer_request in self.infer_queue:
			infer_request.cancel()
		print(f"Cancelled all inference requests, hopefully.")
		start = time.time()
		self.infer_queue.wait_all()
		end = time.time()
		print(f"Time spent after cancellation: {end - start}, and cancellation took: {start - startBefore}")

