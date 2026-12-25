// BSD 3-Clause License
//
// Copyright (c) 2023, Dror Smolarsky
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
//
// 1. Redistributions of source code must retain the above copyright notice,
//    this list of conditions and the following disclaimer.
//
// 2. Redistributions in binary form must reproduce the above copyright notice,
//    this list of conditions and the following disclaimer in the documentation
//    and/or other materials provided with the distribution.
//
// 3. Neither the name of the copyright holder nor the names of its
//    contributors may be used to endorse or promote products derived from
//    this software without specific prior written permission.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
// ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
// LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
// CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
// SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
// INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
// CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
// ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
// POSSIBILITY OF SUCH DAMAGE.

#import "Renderer.h"

@import Foundation;
@import Cocoa;
@import Metal;
@import simd;

#include "common_types.h"

@implementation Renderer {
  id<MTLDevice> _device;
  id<MTLCommandQueue> _queue;
  id<MTLRenderPipelineState> _state;
}

- (instancetype)initWithDevice:(id<MTLDevice>)device view:(nonnull MTKView*)view {
  _device = device;
  if (nil == _device) {
    NSLog(@"Failed to create Metal device");
    return nil;
  }
  _queue = [_device newCommandQueue];
  if (nil == _queue) {
    NSLog(@"Failed to create Metal command queue");
    return nil;
  }
  _state = [self newStateForView:view];
  if (nil == _state) {
    return nil;
  }
  return self;
}

- (void)drawPrimitiveInView:(nonnull MTKView*)view {
  MTLRenderPassDescriptor* renderPassDescriptor = [view currentRenderPassDescriptor];
  if (nil == renderPassDescriptor) {
    return;
  }
  id<MTLCommandBuffer> commandBuffer = [_queue commandBuffer];
  if (nil == commandBuffer) {
    return;
  }
  id<MTLRenderCommandEncoder> commandEncoder =
      [commandBuffer renderCommandEncoderWithDescriptor:renderPassDescriptor];
  commandEncoder.label = @"Render Generated Primitive";
  vector_uint2 viewport = {view.drawableSize.width, view.drawableSize.height};
  [commandEncoder setViewport:(MTLViewport){0.0, 0.0, viewport.x, viewport.y, 0, 1.0}];
  [commandEncoder setRenderPipelineState:_state];
  static const struct Vertex vertices[] = {
      {{-256, -256}, {1, 0, 0, 1}},
      {{256, -256}, {1, 1, 1, 1}},
      {{-256, 256}, {1, 1, 1, 1}},
      {{256, 256}, {1, 0, 0, 1}},
  };
  [commandEncoder
      setObjectBytes:vertices
      length:sizeof(vertices)
      atIndex:ObjectInputIndexVertices];
  [commandEncoder
      setObjectBytes:&viewport
      length:sizeof(viewport)
      atIndex:ObjectInputIndexViewport];
  [commandEncoder
      setMeshBytes:&viewport
      length:sizeof(viewport)
      atIndex:MeshInputIndexViewport];
  [commandEncoder endEncoding];
  id<MTLDrawable> drawable = view.currentDrawable;
  [commandBuffer presentDrawable:drawable];
  [commandBuffer commit];
}

- (id<MTLRenderPipelineState>)newStateForView:(nonnull MTKView*)view {
  NSError* error;
  NSString* mtlDrawGenTriLibraryFile =
      [[NSBundle mainBundle] pathForResource:@"drawgentri" ofType:@"metallib"];
  NSURL* mtlDrawGenTriLibraryURL =
      [NSURL URLWithString:mtlDrawGenTriLibraryFile];
  id<MTLLibrary> mtlDrawGenTriLibrary =
      [_device newLibraryWithURL:mtlDrawGenTriLibraryURL error:&error];
  if (nil == mtlDrawGenTriLibrary) {
    NSLog(@"Failed to create Metal draw generated triangle library\n Error:%@",
        error.localizedDescription);
    return nil;
  }
  id<MTLFunction> objFunc =
      [mtlDrawGenTriLibrary newFunctionWithName:@"objectShader"];
  id<MTLFunction> meshFunc =
      [mtlDrawGenTriLibrary newFunctionWithName:@"meshShader"];
  id<MTLFunction> fragFunc =
      [mtlDrawGenTriLibrary newFunctionWithName:@"fragmentShader"];
  MTLMeshRenderPipelineDescriptor* renderStateDescriptor =
      [[MTLRenderPipelineDescriptor alloc] init];
  renderStateDescriptor.label = @"Draw Generated Colored Primitive";
  renderStateDescriptor.objectFunction = objFunc;
  renderStateDescriptor.meshFunction = meshFunc;
  renderStateDescriptor.fragmentFunction = fragFunc;
  renderStateDescriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat;
  id<MTLRenderPipelineState> renderState = [_device
      newRenderPipelineStateWithDescriptor:renderStateDescriptor error:&error];
  if (nil == renderState) {
    NSLog(@"Failed to create Metal draw generated triangle state\n Error: %@",
        error.localizedDescription);
    return nil;
  }
  return renderState;
}

@end
