
import rclpy
from rclpy.node import Node
import time
class Robot_heartbeat_node(Node):
    def __init__(self):
        super().__init__("The_Heartbeat_Node")
        self.counter = 1
        self.timer=self.create_timer(1.0,self.timer_callback)
        self.get_logger().info("Robot Heartbeat Node is Running")
        
    def timer_callback(self):
        self.get_logger().info(f"Robot heartbeat {self.counter}")
        self.counter +=1

def main(args=None):
    rclpy.init(args=args)
    node = Robot_heartbeat_node()
    rclpy.spin(node)  
    node.destroy_node()
    rclpy.shutdown()


if __name__ == "__main__":
    main()
    
