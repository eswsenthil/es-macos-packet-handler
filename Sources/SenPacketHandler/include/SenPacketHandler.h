//
//  SenPacketHandler.h
//  SenPacketHandler
//
//  Created by Tester on 7.11.2026.
//

#import <Foundation/Foundation.h>

#import <NetworkExtension/NetworkExtension.h>

NS_ASSUME_NONNULL_BEGIN

@interface SenPacketHandler : NSObject

- (NEFilterPacketProviderVerdict)handleContext:(NEFilterPacketContext *)context interface: (nw_interface_t)interface direction:(NETrafficDirection)direction packetBytes:(const void *)packetBytes packetLength:(const size_t)packetLength;

@end

NS_ASSUME_NONNULL_END
