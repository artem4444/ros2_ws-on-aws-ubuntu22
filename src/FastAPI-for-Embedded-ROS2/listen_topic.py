#!/usr/bin/env python3
"""
Simple ROS2 topic listener to verify messages are being published.
This script subscribes to the control commands topic and prints received messages.

ROS2's built-in ros2 topic echo command instead of (or in addition to) listen_topic.py. 
It does the same thing
"""
import rclpy
from rclpy.node import Node
from std_msgs.msg import String
import sys


class TopicListener(Node):
    def __init__(self):
        super().__init__('topic_listener')
        # Subscribe to the control commands topic
        self.subscription = self.create_subscription(
            String,
            '/control/commands',  # Default topic from config
            self.listener_callback,
            10
        )
        self.subscription  # Prevent unused variable warning
        self.get_logger().info('Topic listener started. Listening on /control/commands...')
        self.get_logger().info('Press Ctrl+C to stop.')

    def listener_callback(self, msg):
        self.get_logger().info(f'Received: "{msg.data}"')


def main(args=None):
    rclpy.init(args=args)
    
    listener = TopicListener()
    
    try:
        rclpy.spin(listener)
    except KeyboardInterrupt:
        pass
    finally:
        listener.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()

