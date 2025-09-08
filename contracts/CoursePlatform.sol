// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

/**
 * @title CoursePlatform
 * @dev 在线课程平台智能合约
 * @author Your Name
 */
contract CoursePlatform is ReentrancyGuard, Ownable {
    using Counters for Counters.Counter;
    
    // 课程ID计数器
    Counters.Counter private _courseIdCounter;
    
    // 平台手续费率 (基础点，例如 250 = 2.5%)
    uint256 public platformFeeRate = 250; // 2.5%
    uint256 public constant MAX_FEE_RATE = 1000; // 10%
    
    // 课程结构
    struct Course {
        uint256 courseId;
        string title;
        string description;
        address instructor;
        uint256 price;
        bool isActive;
        uint256 studentCount;
        uint256 createdAt;
    }
    
    // 存储所有课程
    mapping(uint256 => Course) public courses;
    
    // 学生购买记录 courseId => student => hasPurchased
    mapping(uint256 => mapping(address => bool)) public studentPurchases;
    
    // 学生购买的所有课程 student => courseIds[]
    mapping(address => uint256[]) public studentCourses;
    
    // 讲师的课程 instructor => courseIds[]
    mapping(address => uint256[]) public instructorCourses;
    
    // 讲师收益 instructor => amount
    mapping(address => uint256) public instructorEarnings;
    
    // 平台收益
    uint256 public platformEarnings;
    
    // 事件定义
    event CourseCreated(
        uint256 indexed courseId,
        address indexed instructor,
        string title,
        uint256 price
    );
    
    event CoursePriceUpdated(
        uint256 indexed courseId,
        uint256 oldPrice,
        uint256 newPrice
    );
    
    event CoursePurchased(
        uint256 indexed courseId,
        address indexed student,
        uint256 price,
        uint256 platformFee,
        uint256 instructorEarning
    );
    
    event EarningsWithdrawn(
        address indexed instructor,
        uint256 amount
    );
    
    event CourseStatusUpdated(
        uint256 indexed courseId,
        bool isActive
    );
    
    event PlatformFeeRateUpdated(
        uint256 oldRate,
        uint256 newRate
    );
    
    // 修饰符
    modifier courseExists(uint256 _courseId) {
        require(_courseId > 0 && _courseId <= _courseIdCounter.current(), "Course does not exist");
        _;
    }
    
    modifier onlyInstructor(uint256 _courseId) {
        require(courses[_courseId].instructor == msg.sender, "Only course instructor can perform this action");
        _;
    }
    
    modifier courseActive(uint256 _courseId) {
        require(courses[_courseId].isActive, "Course is not active");
        _;
    }
    
    constructor() {
        // 构造函数可以为空，使用默认值
    }
    
    /**
     * @dev 创建新课程
     * @param _title 课程标题
     * @param _description 课程描述
     * @param _price 课程价格 (wei)
     */
    function createCourse(
        string memory _title,
        string memory _description,
        uint256 _price
    ) external returns (uint256) {
        require(bytes(_title).length > 0, "Course title cannot be empty");
        require(_price > 0, "Course price must be greater than 0");
        
        _courseIdCounter.increment();
        uint256 newCourseId = _courseIdCounter.current();
        
        courses[newCourseId] = Course({
            courseId: newCourseId,
            title: _title,
            description: _description,
            instructor: msg.sender,
            price: _price,
            isActive: true,
            studentCount: 0,
            createdAt: block.timestamp
        });
        
        instructorCourses[msg.sender].push(newCourseId);
        
        emit CourseCreated(newCourseId, msg.sender, _title, _price);
        
        return newCourseId;
    }
    
    /**
     * @dev 设置课程价格
     * @param _courseId 课程ID
     * @param _newPrice 新价格
     */
    function setCoursePrice(uint256 _courseId, uint256 _newPrice) 
        external 
        courseExists(_courseId) 
        onlyInstructor(_courseId) 
    {
        require(_newPrice > 0, "Price must be greater than 0");
        
        uint256 oldPrice = courses[_courseId].price;
        courses[_courseId].price = _newPrice;
        
        emit CoursePriceUpdated(_courseId, oldPrice, _newPrice);
    }
    
    /**
     * @dev 购买课程
     * @param _courseId 课程ID
     */
    function buyCourse(uint256 _courseId) 
        external 
        payable 
        nonReentrant 
        courseExists(_courseId) 
        courseActive(_courseId) 
    {
        Course storage course = courses[_courseId];
        
        require(msg.sender != course.instructor, "Instructor cannot buy their own course");
        require(!studentPurchases[_courseId][msg.sender], "Course already purchased");
        require(msg.value == course.price, "Incorrect payment amount");
        
        // 计算平台手续费和讲师收益
        uint256 platformFee = (msg.value * platformFeeRate) / 10000;
        uint256 instructorEarning = msg.value - platformFee;
        
        // 更新记录
        studentPurchases[_courseId][msg.sender] = true;
        studentCourses[msg.sender].push(_courseId);
        course.studentCount++;
        
        // 更新收益
        instructorEarnings[course.instructor] += instructorEarning;
        platformEarnings += platformFee;
        
        emit CoursePurchased(_courseId, msg.sender, msg.value, platformFee, instructorEarning);
    }
    
    /**
     * @dev 检查用户是否有课程访问权限
     * @param _courseId 课程ID
     * @param _student 学生地址
     * @return 是否有访问权限
     */
    function hasAccess(uint256 _courseId, address _student) 
        external 
        view 
        courseExists(_courseId) 
        returns (bool) 
    {
        // 讲师总是有访问权限
        if (courses[_courseId].instructor == _student) {
            return true;
        }
        
        // 检查学生是否已购买课程
        return studentPurchases[_courseId][_student];
    }
    
    /**
     * @dev 讲师提取收益
     */
    function withdrawEarnings() external nonReentrant {
        uint256 amount = instructorEarnings[msg.sender];
        require(amount > 0, "No earnings to withdraw");
        
        instructorEarnings[msg.sender] = 0;
        
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed");
        
        emit EarningsWithdrawn(msg.sender, amount);
    }
    
    /**
     * @dev 平台管理员提取平台收益
     */
    function withdrawPlatformEarnings() external onlyOwner nonReentrant {
        uint256 amount = platformEarnings;
        require(amount > 0, "No platform earnings to withdraw");
        
        platformEarnings = 0;
        
        (bool success, ) = payable(owner()).call{value: amount}("");
        require(success, "Transfer failed");
    }
    
    /**
     * @dev 更新课程状态（激活/停用）
     * @param _courseId 课程ID
     * @param _isActive 新状态
     */
    function updateCourseStatus(uint256 _courseId, bool _isActive) 
        external 
        courseExists(_courseId) 
        onlyInstructor(_courseId) 
    {
        courses[_courseId].isActive = _isActive;
        emit CourseStatusUpdated(_courseId, _isActive);
    }
    
    /**
     * @dev 设置平台手续费率（仅限管理员）
     * @param _newFeeRate 新的手续费率（基础点）
     */
    function setPlatformFeeRate(uint256 _newFeeRate) external onlyOwner {
        require(_newFeeRate <= MAX_FEE_RATE, "Fee rate too high");
        
        uint256 oldRate = platformFeeRate;
        platformFeeRate = _newFeeRate;
        
        emit PlatformFeeRateUpdated(oldRate, _newFeeRate);
    }
    
    /**
     * @dev 获取课程详细信息
     * @param _courseId 课程ID
     */
    function getCourse(uint256 _courseId) 
        external 
        view 
        courseExists(_courseId) 
        returns (
            uint256 courseId,
            string memory title,
            string memory description,
            address instructor,
            uint256 price,
            bool isActive,
            uint256 studentCount,
            uint256 createdAt
        ) 
    {
        Course memory course = courses[_courseId];
        return (
            course.courseId,
            course.title,
            course.description,
            course.instructor,
            course.price,
            course.isActive,
            course.studentCount,
            course.createdAt
        );
    }
    
    /**
     * @dev 获取讲师的所有课程
     * @param _instructor 讲师地址
     */
    function getInstructorCourses(address _instructor) external view returns (uint256[] memory) {
        return instructorCourses[_instructor];
    }
    
    /**
     * @dev 获取学生的所有课程
     * @param _student 学生地址
     */
    function getStudentCourses(address _student) external view returns (uint256[] memory) {
        return studentCourses[_student];
    }
    
    /**
     * @dev 获取当前课程总数
     */
    function getTotalCourses() external view returns (uint256) {
        return _courseIdCounter.current();
    }
    
    /**
     * @dev 获取讲师收益
     * @param _instructor 讲师地址
     */
    function getInstructorEarnings(address _instructor) external view returns (uint256) {
        return instructorEarnings[_instructor];
    }
    
    /**
     * @dev 紧急暂停合约（仅限管理员）
     * 注意：这里没有实现完整的暂停功能，可以根据需要添加 Pausable 合约
     */
    receive() external payable {
        revert("Direct payments not allowed");
    }
    
    fallback() external payable {
        revert("Function not found");
    }
}