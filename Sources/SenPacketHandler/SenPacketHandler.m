//
//  SenPacketHandler.m
//  SenPacketHandler
//
//  Created by Tester on 7.11.2026.
//

#import "SenPacketHandler.h"

//#import "dhcp.h" // from SenAppleDHCP

// ether
#include <net/ethernet.h>

// IP
#include <netinet/in.h>
#include <netinet/ip.h>

// UDP
#include <netinet/udp.h>

// BOOTREQUEST
#include <netinet/bootp.h>

#import <OSLog/OSLog.h>
#import <NetworkExtension/NetworkExtension.h>
#import <Foundation/Foundation.h>

@import SenSequenceNumberGenerator; // Swift Package
@import SnefPacketProviderXpc; // Swift Package

@interface SenPacketHandler()

@property SenSequenceNumberGenerator *sequenceNumberGenerator;

@end

@implementation SenPacketHandler

- (instancetype)init {
    if (self = [super init]) {
        _sequenceNumberGenerator = [[SenSequenceNumberGenerator alloc] initWithStorageKey:@"SenPacketHandler" startValue:1 maxLimit:INT64_MAX userDefaults:NSUserDefaults.standardUserDefaults];
    }
    return self;
}


- (NEFilterPacketProviderVerdict)handleContext:(NEFilterPacketContext *)context interface: (nw_interface_t)interface direction:(NETrafficDirection)direction packetBytes:(const void *)packetBytes packetLength:(const size_t)packetLength
{
    NSData *dhcpData = [SenPacketHandler copyDHCPRequestFromFrameBytes:packetBytes];
    
    if (dhcpData != nil) {
        NSDate *date = NSDate.now;
        const char *interfaceNameCPtr = nw_interface_get_name(interface);
        NSString *interfaceNameStr = [NSString stringWithUTF8String:interfaceNameCPtr];
        int64_t seqNum = [self.sequenceNumberGenerator next];
        [[SnefPacketProviderXpc shared] sendDHCPData:dhcpData sequence:seqNum date:date interfaceName:interfaceNameStr responseHandler:^(BOOL isSuccess) {
            // do nothing
        }];
    }
    
    return NEFilterPacketProviderVerdictAllow;
}

+ (NSData*)copyDHCPRequestFromFrameBytes:(const uint8_t*)bytes
{
    const uint8_t *data = bytes;
    
    const ether_header_t *frame = (const ether_header_t *)data;
    
    if (frame->ether_type != ntohs(ETHERTYPE_IP)) {
//        os_log_t customLog = os_log_create("fi.cheka.vunthool", "SenPacketHandler");
//        os_log_with_type(customLog, OS_LOG_TYPE_INFO, "ether_type not IP!");
        return nil;
    }
        
    data += sizeof(ether_header_t);
    
    const struct ip *ip_header = (const struct ip *)data;
    if (ip_header->ip_p != IPPROTO_UDP) {
//        os_log_t customLog = os_log_create("fi.cheka.vunthool", "SenPacketHandler");
//        os_log_with_type(customLog, OS_LOG_TYPE_INFO, "ip_p not UDP!");
        return nil;
    }
    
    const uint16_t WORD_32_BIT = 4;
    const uint16_t ip_header_len = ip_header->ip_hl * WORD_32_BIT;
        
    data += ip_header_len;
    
    const struct udphdr *udp_header = (const struct udphdr *)data;
    
    if (udp_header->uh_sport != htons(68)) {
//        os_log_t customLog = os_log_create("fi.cheka.vunthool", "SenPacketHandler");
//        os_log_with_type(customLog, OS_LOG_TYPE_INFO, "uh_sport not 68!");
        return nil;
    }
    
    if (udp_header->uh_dport != htons(67)) {
        os_log_t customLog = os_log_create("fi.cheka.vunthool", "SenDHCPParser");
        os_log_with_type(customLog, OS_LOG_TYPE_INFO, "uh_dport not 67!");
        return nil;
    }
    
    data += sizeof(struct udphdr);
    
//    const struct dhcp *dhcp_params = (const struct dhcp*)data;
//    
//    if (dhcp_params->dp_op != BOOTREQUEST) {
//        os_log_t customLog = os_log_create("fi.cheka.vunthool", "SenDHCPParser");
//        os_log_with_type(customLog, OS_LOG_TYPE_INFO, "dp_op not BOOTREQUEST!");
//        return nil;
//    }

    NSData *dhcpData = [[NSData alloc] initWithBytes:data length:ntohs(udp_header->uh_ulen) ];
    
    return dhcpData;
}

@end
