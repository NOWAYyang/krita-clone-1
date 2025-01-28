#!/bin/python3
'''
    SPDX-FileCopyrightText: 2024 Agata Cacko <cacko.azh@gmail.com>

    This file is part of Fast Sketch Cleanup Plugin  for Krita

    SPDX-License-Identifier: GPL-3.0-or-later
'''

import numpy as np
from PyQt5.QtGui import QImage
from PyQt5.QtCore import QBuffer, QByteArray


from PIL import Image
import sys

def invert(data: np.ndarray) -> np.ndarray:
    return 1.0 - data

def isNormalizedShapeNumpy(array: np.ndarray) -> bool:
    if len(array.shape) != 4:
        return False
    if array.shape[0] != 1:
        return False
    if array.shape[1] != 1:
        return False
    return True

def isNormalizedNumpy(array: np.ndarray) -> bool:
    if len(array.shape) != 4:
        return False
    if array.shape[0] != 1:
        return False
    if array.shape[1] != 1:
        return False
    
    if np.max(array) > 2: # probably range 0-255, not 0.0-1.0
        return False
    if np.min(array) < -1:
        return False
    
    return True
    



def ensureSizeDivisableBy(size, divisableBy) -> int:
    
    howMany : int = int(size/divisableBy)
    rest : int = int(size%divisableBy)
    print(f"#### Sizes: size: {size} howmany: {howMany} rest: {rest}")
    if rest > 0:
        howMany += 1
    print(f"#### End result: {int(howMany*divisableBy)}")
    return int(howMany*divisableBy)
    #return int((math.ceil(size - 1)/8)*


def clipOrExtendToSize(numpyArray: np.ndarray, expectedShape: tuple) -> np.ndarray:
    if not isNormalizedNumpy(numpyArray):
        assert(False), f"Only use clipOrExtendToSize on normalized arrays, current shape: {numpyArray.shape}, expectedShape was: {expectedShape}, max = {np.max(numpyArray)}, min = {np.min(numpyArray)}"
        return
    
    if numpyArray.shape != expectedShape:
        widthExpected = expectedShape[2]
        heightExpected = expectedShape[3]
        widthCurrent = numpyArray.shape[2]
        heightCurrent = numpyArray.shape[3]

        print(f"### Shape actual: {numpyArray.shape}, expected: {expectedShape}")
        
        if (widthCurrent < widthExpected):
            numpyArray = np.pad(numpyArray, ((0, 0), (0, 0), (0, widthExpected - widthCurrent), (0, 0)), 'edge')
            print(f"### (2) Shape actual: {numpyArray.shape}, expected: {expectedShape}")
        
        
        if (heightCurrent < heightExpected):
            numpyArray = np.pad(numpyArray, ((0, 0), (0, 0), (0, 0), (0, heightExpected - heightCurrent)), 'edge')
            print(f"### (3) Shape actual: {numpyArray.shape}, expected: {expectedShape}")
        
        

        numpyArray = numpyArray[:, :, 0:widthExpected, 0:heightExpected]
        print(f"### (4) Shape actual: {numpyArray.shape}, expected: {expectedShape}")
        
        

    return numpyArray

def cutToSamples(numpyArray: np.ndarray, expectedShape: tuple, samplesCount: int):
    
    fullExpectedShape = (1, 1, expectedShape[2]*samplesCount, expectedShape[3]*samplesCount)
    numpyArray = clipOrExtendToSize(numpyArray, fullExpectedShape)
    response = []
    width = expectedShape[2]
    height = expectedShape[3]
    for i in range(samplesCount):
        for j in range(samplesCount):
            response.append((i, j, numpyArray[:, :, (i*width):((i + 1)*width), (j*height):((j+1)*height)]))
    return (response, fullExpectedShape)




def extendToBeDivisable(numpyArray: np.ndarray, divisableBy: int) -> np.ndarray:
    if len(numpyArray.shape) == 4 and numpyArray.shape[0] == 1 and numpyArray.shape[1] == 1:
        width = numpyArray.shape[2]
        height = numpyArray.shape[3]

        width = ensureSizeDivisableBy(numpyArray.shape[2], divisableBy)
        height = ensureSizeDivisableBy(numpyArray.shape[3], divisableBy)


        return clipOrExtendToSize(numpyArray, (0, 0, width, height))

        widthDiff = ensureSizeDivisableBy(width, divisableBy) - width
        heightDiff = ensureSizeDivisableBy(height, divisableBy) - height
        
        numpyArray = np.pad(numpyArray, ((0, 0), (0, 0), (0, widthDiff), (0, heightDiff)), 'edge') # edge will allow for black or white values when needed
    
    return numpyArray
    



def byteArrayToString(data, maxBytes = 20):
    response = ""
    for i in range(maxBytes):
        #b = int.from_bytes(data[i], "little")
        k: int = data[i]
        response += f"{k}" + " "
    return response

def numpyArrayShortened(data: np.ndarray, maxBytes = 20):
    response = ""
    oneDim = data.reshape((-1))
    for i in range(min(maxBytes, len(oneDim))):
        response += f"{oneDim[i]}" + " "
    return response


def convertImageToNumpy(data, width, height, strides):

    print(f"data really is: {data} {width} {height}")
    #numpyarray = np.ndarray((width, height, 1), buffer=data, dtype=np.uint8)
    print(f"")
    numpyarray = np.frombuffer(data, dtype=np.uint8)

    print(f"the numpyarray 1d is = {numpyarray}")

    print(f"bytes per line/strides were: {strides}")
    numpyarray = numpyarray.reshape((strides[1], strides[0], strides[2])) # height, then width
    print(f"Strides: {strides}, therefore shape: {numpyarray.shape}")
    numpyarray = numpyarray[0:height, 0:width]
    print(f"Strides: {strides}, therefore shape later: {numpyarray.shape}")
    


    print(numpyarray.shape)
    print(f"sum of first numpy input: {np.sum(numpyarray)}")
    print(f"numpy array = {numpyArrayShortened(numpyarray, 20)}")

    #arr = QByteArray.fromRawData(projection.bits());
    #print(arr)
    #print(projection.bits())
    #print(projection.size().width())
    #print(projection.size().height())

    #newArr = arr.data()

    numpyarray = numpyarray.astype(dtype = np.float32)
    data = numpyarray
    #data = torch.from_numpy(numpyarray)
    #data = torch.unsqueeze(data, 0)
    #data = torch.unsqueeze(data, 0)
    
    
    print(f"shape of data beforehand: {data.shape}")
    data = np.expand_dims(data, 0)
    data = np.expand_dims(data, 0)
    
    print(f"shape of data beforehand squeeze: {data.shape}")
    data = np.squeeze(data, 4)
    data = data/255.0
    

    print(data.shape)
    
    #print(f"###### INVERTING: {invert}", file=sys.stderr)

    print(f"sum of last numpy input: {np.sum(data)}")
    

    print(f"data just before input to the network = {numpyArrayShortened(data, 30)}")

    return data




def saveAsImage(data, filename):
    im = Image.fromarray(data)
    im.save(filename)

def convertOutputToRGBANumpy(output):
    

    #sumAll = np.sum(output)
    #average = np.average(output)

    outputData = output
    
    #print(f"###### INVERTING: {invert}", file=sys.stderr)
    #if invert:
    #    outputData = 1 - outputData
    

    print(f"raw data = {numpyArrayShortened(output, 30)}")

    outputData = outputData.squeeze(0)
    outputData = outputData*255.0
    outputData = np.clip(outputData, 0, 255)


    # --- everything should be black, and the grey value should be the 1-transparency
    width = output.shape[2]
    height = output.shape[3]

    print(f"The shape currently is: {outputData.shape}")
    outputToImage = outputData.squeeze(0)
    #outputToImage = outputToImage
    print(f"The shape currently is: {outputToImage.shape}")
    #outputToImage = outputToImage.reshape((width, height, 1))
    outputRGB = np.zeros((width, height, 3), dtype=np.uint8)
    outputRGB[:, :, 0] = outputToImage
    outputRGB[:, :, 1] = outputToImage
    outputRGB[:, :, 2] = outputToImage

    outputRGBA = np.zeros((width, height, 4), dtype=np.uint8)
    outputRGBA[:, :, (0, 1, 2)] = outputRGB
    outputRGBA[:, :, 3] = np.ones((width, height))*255
    

    #print(f"output to image final: {numpyArrayShortened(outputRGB, 30)}")
    
    #print(f"The shape currently is: {outputRGB.shape}")
    
    
    
    #print(f"output shape = {output.shape}, width = {width}, height = {height}")

    #outputDataOneDim = outputData.reshape((-1))


    #print(f"first 10 bytes: {numpyArrayShortened(outputDataOneDim, 10)}")

    #print(f"outputData before big stuff: {numpyArrayShortened(outputData, 10)}")
    #print(f"outputDataOneDim: {numpyArrayShortened(outputDataOneDim, 10)}")
    

    #outputDataOneDim = outputDataOneDim.astype(np.uint8)
    #outputRGB = outputRGB.astype(np.uint8)
    return outputRGBA

def convertOutputRGBAToLayerData(outputRGBA):
    return outputRGBA.tobytes()


def convertOutputToLayerData(output):
    return convertOutputRGBAToLayerData(convertOutputToRGBANumpy(output))



def convertNumpyToPillow(numpyInput: np.ndarray) -> Image:
    #channels = numpyInput.shape[2]
    #preview = QImage()
    #if channels == 4:
    #    preview = QImage(numpyArray.data, numpyArray.shape[0], numpyArray.shape[1], QImage.Format_RGBA8888)
    #elif channels == 1:
    #    preview = QImage(numpyArray.data, numpyArray.shape[0], numpyArray.shape[1], QImage.Format_Grayscale8)
    #elif (numpyArray.shape[0] == 1 and numpyArray.shape[1] == 1 and len(numpyArray.shape) == 4):
    if (len(numpyInput.shape) == 4):
        print(f"Shapes: {numpyInput.shape}, {np.squeeze(numpyInput, 0).shape}, {np.squeeze(np.squeeze(numpyInput, 0), 0).shape}")
        squeezed = np.squeeze(np.squeeze(numpyInput, 0), 0)
        squeezed = squeezed*255
        squeezed = squeezed.clip(0, 255)
        squeezed = squeezed.astype(dtype=np.int8)
        print(f"*** Shape of the pillow image, after converting = {squeezed.shape}, first few numbers: {squeezed[0][0]} {squeezed[0][1]} {squeezed[0][2]} {squeezed[0][3]} ")
        #print(f"*** the pixel I'm interested in: {squeezed[467, 204]}")

        pillowImage = Image.fromarray(squeezed, mode = "L")
        print(f"*** and pixels are: {pillowImage.getpixel((0, 0))}, {pillowImage.getpixel((0, 1))}")
        #print(f"*** the pixel I'm interested in: {pillowImage.getpixel((204, 467))} or {pillowImage.getpixel((467, 204))}")
        return pillowImage
    else:
        print(f"ERROR: convertNumpyToPillow: The shape of numpy array is: {numpyInput.shape}")
        return Image()

def convertPillowToNumpy(pillowImage) -> np.ndarray:
    numpyInput = np.asarray(pillowImage)
    print(f"Shape of the pillow image = {numpyInput.shape}, first few numbers: {numpyInput[0][0]} {numpyInput[0][1]} {numpyInput[0][2]} {numpyInput[0][3]} ")
    #print(f"...and for the test image: {numpyInput[204, 467]} while pillow pixel was: {pillowImage.getpixel((204, 467))}; check if mixed up axis: {numpyInput[467, 204]} ")
    numpyInput = numpyInput.reshape((1, 1, numpyInput.shape[0], numpyInput.shape[1]))
    numpyInput = numpyInput.astype(dtype=float)
    numpyInput = numpyInput/255.0
    print(f"Shape of the pillow image = {numpyInput.shape}, first few numbers: {numpyInput[0][0][0][0]}")
    #print(f"...and for the test image: {numpyInput[0, 0, 204, 467]}, {numpyInput[0, 0, 467, 204]}")
    numpyInput = numpyInput.clip(0.0, 1.0)
    return numpyInput


def convertQImageToNumpy(image):

    print(f"Format of the image = {image.format()}")
    image.convertTo(QImage.Format_Grayscale8)
    print(f"Format of the image after conversion = {image.format()}")
    
    projection = image
    width = projection.size().width()
    height = projection.size().height()
    print(f"Format of the image after conversion = {projection.format()}")
    print(f"projection.size().width(): {projection.size().width()}")
    print(f"projection.size().height(): {projection.size().height()}")
    print(f"width = {width}, height = {height}")
    #bitsy1 = projection.bits()
    #bitsy1.setsize(height*width)
    #print(f"first ten bytes in projection: {byteArrayToString(bitsy1, 10)}")

    projection = projection.convertToFormat(QImage.Format_Grayscale8)

    print(f"Format of the image after conversion again = {projection.format()}")

    bitsy = projection.bits()
    print(f"qimaga'es size in bytes: {projection.sizeInBytes()} and expected: {height*width}")
    #bitsy.setsize(height*width)
    print(f"Size of the projection, again: {projection.width()} {projection.height()}")
    bitsy.setsize(projection.sizeInBytes())
    heightActual = height 
    widthActual = projection.sizeInBytes()/height
    

    #for i in range(5):
    #    color = projection.pixelColor(i, 0)
        #print(f"Pixel {i} = {color.red()}, {color.blue()}, {color.green()}")
    
    #for i in range(5):
    #    color = projection.pixelColor(i, 1)
        #print(f"Pixel {i} = {color.red()}, {color.blue()}, {color.green()}")
    
    print(f"First 10 bytes in the source: {ord(bitsy[0])} {ord(bitsy[1])} {ord(bitsy[2])} {ord(bitsy[3])}")
    # LET'S SEEE
    response = (convertImageToNumpy(bitsy, width, height, [projection.bytesPerLine(), int(projection.sizeInBytes()/projection.bytesPerLine()), 1]), width, height)
    return response


def convertNumpyToQImage(numpyArray) -> QImage:
    channels = numpyArray.shape[2]
    preview = QImage()
    if channels == 4:
        print(f"Version 1")
        preview = QImage(numpyArray.data, numpyArray.shape[0], numpyArray.shape[1], QImage.Format_RGBA8888)
    elif channels == 1:
        print(f"Version 2")
        preview = QImage(numpyArray.data, numpyArray.shape[0], numpyArray.shape[1], QImage.Format_Grayscale8)
    elif (numpyArray.shape[0] == 1 and numpyArray.shape[1] == 1 and len(numpyArray.shape) == 4):
        # it means it has four dimentions, (1, 1, x, y)
        print(f"Version 3")
        
        converted : np.ndarray = numpyArray.squeeze(0)
        converted = converted.squeeze(0)
        print(f"Shape original = {numpyArray.shape}, now: {converted.shape}")
        #for i in range(3):
        #    for j in range(5):
                #print(f"Pixel ({i}, {j}) = {int(converted[i][j]*255)}")
        converted = converted.reshape((converted.shape[1], converted.shape[0]))
        
        #converted = converted.transpose()
        print(f"Shape after transpose = {converted.shape}")

        #for i in range(5):
        #    for j in range(3):
        #        print(f"Pixel ({i}, {j}) = {int(converted[i][j]*255)}")


        converted = np.expand_dims(converted, axis=2)
        
        converted = converted*255
        converted = converted.astype(np.uint8)
        converted = np.clip(converted, 0, 255)
        print(f"+++ shape new = {converted.shape}")

        byts = bytes(converted.data)
        print(f"bytes = {byts[0]}")
        print(f"First few bytes: {byts[0]}, {byts[1]}, {byts[2]}, {byts[3]}, {byts[4]}, {byts[5]}")
        preview = QImage(bytes(converted.data), converted.shape[0], converted.shape[1], converted.shape[0], QImage.Format_Grayscale8)
        

        #print(f"after that, new is still: {new.shape}")
        #new = np.expand_dims(new, axis=2)
        #new[:, :, 1] = new[:, :, 0]
        #new[:, :, 2] = new[:, :, 0]
        #new[:, :, 3] = new[:, :, 0]

        #preview = QImage(converted.data, new.shape[0], new.shape[1], QImage.Format_RGB888)

        
        
    else:
        print(f"Number of channels: {channels}, shape = {numpyArray.shape}")

    return preview


    
if __name__ == "__main__":
    test1 = b'\x00\x00\x00\xff\x00\x00\x00\xff\x00\x00\x00\xff\x00\x00\x00\xff\x00\x00\x00\xff\x00\x00\x00\xff' # 6 x 4 bytes
    test1array = np.ndarray((24), buffer=test1, strides=[1], dtype=np.uint8)
    test1array2 = np.ndarray((6, 4), buffer=test1, dtype=np.uint8)
    test1array2 = np.ndarray((6, 4, 1), buffer=test1, dtype=np.uint8)
    
    

    print(f"test1 array = {test1array}")
    print(f"test1 array 2 = {test1array2}")
    



    test = np.array([[[10], [20], [30]], [[50], [100], [150]]], dtype=np.uint8)

    testbytes = test.tobytes()
    print(f"test bytes = {byteArrayToString(testbytes, 6)}")
    testarray = np.ndarray((6), dtype=np.uint8, buffer=testbytes)
    testarray2 = np.frombuffer(testbytes, dtype=np.uint8)
    
    print(f"test array = {testarray}, {testarray2}")


    print(f"test = {test}, TEST SHAPE = {test.shape}")
    result1 = convertImageToNumpy(test, 3, 2, [1, 1, 1])
    result2 = convertOutputToLayerData(result1, 0)
    print(result2)
