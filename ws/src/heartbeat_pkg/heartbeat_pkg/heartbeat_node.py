
import rclpy
from rclpy.node import Node

def main(args=None):
    rclpy.init(args=args)
    node = Node("The_heartbeat_node")
    node.get_logger().info("Robot heartbeat started")
    node.destroy_node()
    rclpy.shutdown()


if __name__ == "__main__":
    main()
    
