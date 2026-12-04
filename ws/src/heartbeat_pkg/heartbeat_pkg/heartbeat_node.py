
import rclpy
from rclpy.node import Node
import time
class Robot_heartbeat_node(Node):
    def __innit__(self):
        





def main(args=None):
    rclpy.init(args=args)
    node = Node("The_heartbeat_node")
    counter = 0
    while counter < 20:
        node.get_logger().info("Robot heartbeat started")
        time.sleep(1)
        counter +=1        
    node.destroy_node()
    rclpy.shutdown()


if __name__ == "__main__":
    main()
    
