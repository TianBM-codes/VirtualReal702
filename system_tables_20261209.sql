-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: 127.0.0.1    Database: db_simu_real_test
-- ------------------------------------------------------
-- Server version	8.0.46-0ubuntu0.24.04.5

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `t_algorithm_info`
--

DROP TABLE IF EXISTS `t_algorithm_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_algorithm_info` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '算法信息主键id',
  `algorithm_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '算法名称',
  `input_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'input文件路径',
  `algorithm_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '算法路径',
  `algorithm_type` int DEFAULT '0' COMMENT '算法类型：0-python',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '算法信息表主键索引'
) ENGINE=InnoDB AUTO_INCREMENT=59 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='算法信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_algorithm_info`
--

LOCK TABLES `t_algorithm_info` WRITE;
/*!40000 ALTER TABLE `t_algorithm_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_algorithm_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_archive_info`
--

DROP TABLE IF EXISTS `t_archive_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_archive_info` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '归档信息主键id',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '文件名称',
  `file_type` smallint DEFAULT NULL COMMENT '模型类别：0.电子化表单归档,1.安装模型归档,2.试验测点模型归档,3.试验加载模型归档,4.试验测量模型归档,5.试验媒体文件归档,6.生成报告',
  `file_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '文件路径',
  `security_class` tinyint unsigned DEFAULT NULL COMMENT '密级',
  `user_id_scope` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '知悉范围个人id，JSON类型字段，JSONArray',
  `measure_id` bigint DEFAULT NULL COMMENT '试验测量id',
  `is_allow_del` smallint DEFAULT NULL COMMENT '是否允许删除：1-可以删除，0-不能删除',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '归档信息表主键索引',
  KEY `t_archive_info_measure_id_index` (`measure_id`) USING BTREE COMMENT '试验测量id'
) ENGINE=InnoDB AUTO_INCREMENT=5034 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='归档信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_archive_info`
--

LOCK TABLES `t_archive_info` WRITE;
/*!40000 ALTER TABLE `t_archive_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_archive_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_audit_log_gm`
--

DROP TABLE IF EXISTS `t_audit_log_gm`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_audit_log_gm` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '日志主键',
  `subject` bigint DEFAULT NULL COMMENT '主体（用户/系统账号）',
  `object` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '客体（被操作资源标识）',
  `details` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci COMMENT '详情（旧值/新值/ diff）',
  `result` int DEFAULT NULL COMMENT '0失败 1成功',
  `entry_stamp` datetime DEFAULT NULL COMMENT '入库时间',
  `level` int DEFAULT NULL COMMENT '0紧急 1警报 2关键 3错误 4警告 5通知 6信息 7调试',
  `log_type` int DEFAULT NULL COMMENT '日志类型：1系统管理员 2授权 3安全审计员 4普通用户 5异常和犯规 6其他',
  `behaviour_type` int DEFAULT NULL COMMENT '1一般 2异常 3违规',
  `op_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '操作类型（UPLOAD/DOWNLOAD/DELETE...）',
  `ip` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'ip',
  `resource` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'resource',
  `app_info` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '应用节点（appId@ip）',
  `reservation` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '保留字段',
  `hmac_sm3` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'HMAC-SM3 签名值',
  `security_class` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '密级：0-内部，1-一般，2-重要，3核心',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=18052 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_audit_log_gm`
--

LOCK TABLES `t_audit_log_gm` WRITE;
/*!40000 ALTER TABLE `t_audit_log_gm` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_audit_log_gm` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_cam_point_info`
--

DROP TABLE IF EXISTS `t_cam_point_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_cam_point_info` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '摄像头测点信息 ID，自增主键',
  `cam_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '摄像头名称',
  `cam_ip` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '摄像头 IP',
  `cam_user_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '摄像头登录用户名',
  `cam_password` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '摄像头登录密码',
  `app` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '流 app 名称（非中文）',
  `resp_url_channel1` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'RTSP 可见光 URL',
  `resp_url_channel2` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'RTSP 热成像 URL',
  `point_id` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '测点 ID 列表，JSONArray',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '摄像头测点信息表主键索引'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='摄像头测点信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_cam_point_info`
--

LOCK TABLES `t_cam_point_info` WRITE;
/*!40000 ALTER TABLE `t_cam_point_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_cam_point_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_channel_info`
--

DROP TABLE IF EXISTS `t_channel_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_channel_info` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '通道信息 ID，自增主键',
  `channel_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '通道名称',
  `measure_point_id` bigint DEFAULT NULL COMMENT '测点id',
  `test_work_condition_id` bigint DEFAULT NULL COMMENT '工况id',
  `type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '传感器类型',
  `direction` int DEFAULT '1' COMMENT '方向：1-x，2-y，3-z',
  `data_operate` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT '+' COMMENT '数据操作 + - 默认+',
  `type_id` bigint DEFAULT NULL COMMENT '传感器id',
  `is_from_test_data` int DEFAULT '0' COMMENT '是否是从试验数据中获取的测点 1是',
  `normal_data` double DEFAULT NULL COMMENT '正常值范围',
  `monitor_data` double DEFAULT NULL COMMENT '关注值',
  `alarm_data` double DEFAULT NULL COMMENT '报警值',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  `image_file` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT 'image_file',
  PRIMARY KEY (`id`) USING BTREE COMMENT '通道点信息表主键',
  KEY `t_channel_info_measure_point_id_test_work_condition_id_index` (`measure_point_id`,`test_work_condition_id`) USING BTREE COMMENT '测点索引'
) ENGINE=InnoDB AUTO_INCREMENT=446292 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='通道信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_channel_info`
--

LOCK TABLES `t_channel_info` WRITE;
/*!40000 ALTER TABLE `t_channel_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_channel_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_condition_relation`
--

DROP TABLE IF EXISTS `t_condition_relation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_condition_relation` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '试验工况关系信息 ID，自增主键',
  `table_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '表头名称',
  `table_unit` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '表头单位',
  `condition_id` bigint unsigned NOT NULL COMMENT '工况id',
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '每行数据，数组',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '试验工况关系信息表主键',
  KEY `t_condition_relation_condition_id` (`condition_id`) USING BTREE COMMENT '工况id索引'
) ENGINE=InnoDB AUTO_INCREMENT=508 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='试验工况关系信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_condition_relation`
--

LOCK TABLES `t_condition_relation` WRITE;
/*!40000 ALTER TABLE `t_condition_relation` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_condition_relation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_condition_relation_old`
--

DROP TABLE IF EXISTS `t_condition_relation_old`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_condition_relation_old` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '试验工况关系信息 ID，自增主键',
  `level_num` bigint NOT NULL COMMENT '保载等级',
  `load_num` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '载荷大小',
  `condition_id` bigint unsigned NOT NULL COMMENT '工况id',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '试验工况关系信息表主键',
  KEY `t_condition_relation_condition_id` (`condition_id`) USING BTREE COMMENT '工况id索引'
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='试验工况关系信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_condition_relation_old`
--

LOCK TABLES `t_condition_relation_old` WRITE;
/*!40000 ALTER TABLE `t_condition_relation_old` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_condition_relation_old` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_department`
--

DROP TABLE IF EXISTS `t_department`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_department` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '部门信息 ID，自增主键',
  `department_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '部门名称',
  `department_level` tinyint unsigned NOT NULL COMMENT '部门等级',
  `superior_department_id` bigint unsigned DEFAULT NULL COMMENT '上级部门id，没有上级部门，这个值为0',
  `system_id` bigint DEFAULT NULL COMMENT '中台id',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '部门信息表主键'
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='部门信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_department`
--

LOCK TABLES `t_department` WRITE;
/*!40000 ALTER TABLE `t_department` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_department` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_file_info`
--

DROP TABLE IF EXISTS `t_file_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_file_info` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '文件信息主键id',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '文件名称',
  `file_type` smallint DEFAULT NULL COMMENT '模型类别：0-模型文件，file_url为原始格式，url2为obj，url3为fbx',
  `file_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '原始格式文件路径',
  `file_url2` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'obj文件路径',
  `file_url3` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '前端obj文件路径',
  `file_url4` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '轻量化路径',
  `thumbnail` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模型缩略图路径',
  `video` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '视频路径',
  `preview` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '3dvs',
  `pdf` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'pdf路径',
  `file_version` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '文件版本',
  `security_class` tinyint unsigned DEFAULT NULL COMMENT '密级',
  `user_id_scope` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '知悉范围个人id，JSON类型字段，JSONArray',
  `other_id` bigint DEFAULT NULL COMMENT '其他表id，如果是模型则是模型表id',
  `is_use` smallint DEFAULT NULL COMMENT '是否使用：1-使用，0-不使用',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '文件信息表主键索引'
) ENGINE=InnoDB AUTO_INCREMENT=111 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='文件信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_file_info`
--

LOCK TABLES `t_file_info` WRITE;
/*!40000 ALTER TABLE `t_file_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_file_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_frame_info`
--

DROP TABLE IF EXISTS `t_frame_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_frame_info` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '坐标系参数ID，自增主键',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '坐标系名称',
  `parent` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '父坐标系名称',
  `x` double DEFAULT '0' COMMENT '平移-X',
  `y` double DEFAULT '0' COMMENT '平移-Y',
  `z` double DEFAULT '0' COMMENT '平移-Z',
  `q0` double DEFAULT '1' COMMENT '旋转-Q0',
  `q1` double DEFAULT '0' COMMENT '旋转-Q1',
  `q2` double DEFAULT '0' COMMENT '旋转-Q2',
  `q3` double DEFAULT '0' COMMENT '旋转-Q3',
  `parent_id` bigint NOT NULL COMMENT '父坐标系id',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '坐标系定义来源，同一文件下的坐标系名称唯一',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '坐标系参数主键'
) ENGINE=InnoDB AUTO_INCREMENT=2377620 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='坐标系参数信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_frame_info`
--

LOCK TABLES `t_frame_info` WRITE;
/*!40000 ALTER TABLE `t_frame_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_frame_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_imc_test_data`
--

DROP TABLE IF EXISTS `t_imc_test_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_imc_test_data` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT 'imc试验数据ID，自增主键',
  `sampling_frequency` int NOT NULL COMMENT '采样率',
  `data_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '通信信息，JSONObject',
  `receive_time` datetime(3) DEFAULT NULL COMMENT '接收数据中的时间戳',
  `count` int DEFAULT NULL COMMENT '数据包序号，从0计数',
  `test_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '试验编码（四期代号）',
  `test_measure_id` bigint DEFAULT NULL COMMENT '试验测量id',
  `major_type` smallint DEFAULT NULL COMMENT '专业分类',
  `origin_id` bigint DEFAULT NULL,
  `test_type` smallint DEFAULT NULL COMMENT '试验类型',
  `version` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '版本号',
  `relative_time` double DEFAULT NULL COMMENT '相对时间',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `t_imc_test_data_test_id_index` (`test_measure_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=7053 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='imc热试验数据信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_imc_test_data`
--

LOCK TABLES `t_imc_test_data` WRITE;
/*!40000 ALTER TABLE `t_imc_test_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_imc_test_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_issue_feedback`
--

DROP TABLE IF EXISTS `t_issue_feedback`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_issue_feedback` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '问题反馈信息自增主键',
  `suggester` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '提出人',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '问题内容',
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '整改情况',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=71 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='问题反馈信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_issue_feedback`
--

LOCK TABLES `t_issue_feedback` WRITE;
/*!40000 ALTER TABLE `t_issue_feedback` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_issue_feedback` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_load_info`
--

DROP TABLE IF EXISTS `t_load_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_load_info` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '加载信息 ID，自增主键',
  `load_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '加载名称',
  `x_position` double unsigned DEFAULT NULL COMMENT '位置x',
  `y_position` double unsigned DEFAULT NULL COMMENT '位置y',
  `z_position` double unsigned DEFAULT NULL COMMENT '位置z',
  `create_user_id` bigint DEFAULT NULL COMMENT '创建人id',
  `test_work_condition_id` bigint DEFAULT NULL COMMENT '工况id',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '加载信息表主键'
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='加载信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_load_info`
--

LOCK TABLES `t_load_info` WRITE;
/*!40000 ALTER TABLE `t_load_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_load_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_measuring_point_info`
--

DROP TABLE IF EXISTS `t_measuring_point_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_measuring_point_info` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '测点信息 ID，自增主键',
  `measuring_point_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '测点名称',
  `x_position` double DEFAULT '0' COMMENT '位置x',
  `y_position` double DEFAULT '0' COMMENT '位置y',
  `z_position` double DEFAULT '0' COMMENT '位置z',
  `x_angle` double DEFAULT '0' COMMENT '角度x',
  `y_angle` double DEFAULT '0' COMMENT '角度y',
  `z_angle` double DEFAULT '0' COMMENT '角度z',
  `coordinate_code` bigint unsigned DEFAULT NULL COMMENT '坐标系代号，预留字段',
  `test_work_condition_id` bigint DEFAULT NULL COMMENT '工况id',
  `node` int DEFAULT NULL COMMENT '仿真数据中的节点号',
  `element` bigint DEFAULT NULL COMMENT '单元节点',
  `sensor_type_id` bigint DEFAULT NULL COMMENT '传感器类型id',
  `is_from_test_data` int DEFAULT '0' COMMENT '是否是从试验数据中获取的测点',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '测点信息表主键'
) ENGINE=InnoDB AUTO_INCREMENT=442501 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='测点信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_measuring_point_info`
--

LOCK TABLES `t_measuring_point_info` WRITE;
/*!40000 ALTER TABLE `t_measuring_point_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_measuring_point_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_model_info`
--

DROP TABLE IF EXISTS `t_model_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_model_info` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '模型信息主键id',
  `model_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模型名称',
  `model_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模型编号',
  `model_type` smallint DEFAULT NULL COMMENT '模型类别：0-试验厂房、1-试验设备、2-试验件、3-试验工位、4-试验工装、5-传感器、7-试验安装',
  `origin` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模型路径',
  `preview` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '预览',
  `pdf` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'pdf路径',
  `video` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '视频路径',
  `cad` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'cad路径',
  `thumbnail` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模型缩略图路径',
  `label_list` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '标签列表',
  `region` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模型区域',
  `security_class` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '密级：0-公开，1-内部，2-秘密，3-机密，4-绝密',
  `user_id_scope` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '知悉范围个人id，JSON类型字段，JSONArray',
  `model_unit` int DEFAULT '0' COMMENT '模型单位：0-mm，1-m',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '模型信息表主键索引'
) ENGINE=InnoDB AUTO_INCREMENT=148 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='模型信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_model_info`
--

LOCK TABLES `t_model_info` WRITE;
/*!40000 ALTER TABLE `t_model_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_model_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_model_label`
--

DROP TABLE IF EXISTS `t_model_label`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_model_label` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '模型标签信息主键id',
  `label_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '标签名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '模型标签信息表主键索引',
  UNIQUE KEY `t_model_label_name_index` (`label_name`) USING BTREE COMMENT '标签名称唯一索引'
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='模型标签信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_model_label`
--

LOCK TABLES `t_model_label` WRITE;
/*!40000 ALTER TABLE `t_model_label` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_model_label` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_mt_data_analysis_file`
--

DROP TABLE IF EXISTS `t_mt_data_analysis_file`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_mt_data_analysis_file` (
  `file_id` bigint NOT NULL AUTO_INCREMENT COMMENT '文件ID',
  `project_id` bigint DEFAULT NULL COMMENT '工程ID',
  `business_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'FZMX:仿真模型 FZJG：仿真结果 CDTD:测点通道 SYSJ：试验数据',
  `file_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '文件Url',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '文件名称',
  `file_size` bigint DEFAULT NULL COMMENT '文件大小',
  `analysis_status` tinyint DEFAULT NULL COMMENT '解析状态 -1:未解析 0:解析中 1:解析完成 2:解析失败',
  `error_msg` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '解析结果',
  `analysis_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '解析Url',
  `data_source` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '数据来源 SJZT：数据中台  XSPT：虚实平台 LOCAL：本地上传',
  `uuid` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'uuid',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  `security_class` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '密级：0-内部，1-公开，2-秘密，3-机密，4绝密',
  PRIMARY KEY (`file_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1413 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='力学试验-数据解析文件';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_mt_data_analysis_file`
--

LOCK TABLES `t_mt_data_analysis_file` WRITE;
/*!40000 ALTER TABLE `t_mt_data_analysis_file` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_mt_data_analysis_file` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_mt_py_fem_element_pairs`
--

DROP TABLE IF EXISTS `t_mt_py_fem_element_pairs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_mt_py_fem_element_pairs` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `pid` bigint NOT NULL COMMENT '工程ID',
  `point` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '测点',
  `element` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '单元',
  `match_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '匹配类型  完全覆盖:WQFG  部分覆盖:BFFG',
  `stress_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '应力类型 应力平滑区:YLPHQ 应力集中区:YLJZQ 应力梯度区:YLTDQ',
  PRIMARY KEY (`id`,`pid`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='一致性评价单元匹配';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_mt_py_fem_element_pairs`
--

LOCK TABLES `t_mt_py_fem_element_pairs` WRITE;
/*!40000 ALTER TABLE `t_mt_py_fem_element_pairs` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_mt_py_fem_element_pairs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_mt_py_fem_frequency_responses`
--

DROP TABLE IF EXISTS `t_mt_py_fem_frequency_responses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_mt_py_fem_frequency_responses` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `pid` bigint DEFAULT NULL COMMENT '工程ID',
  `data_source` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '数据来源',
  `mode` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '阶次	',
  `scatter` float DEFAULT NULL COMMENT '离散度',
  `value` float DEFAULT NULL COMMENT '当前值',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1378 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='频率响应表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_mt_py_fem_frequency_responses`
--

LOCK TABLES `t_mt_py_fem_frequency_responses` WRITE;
/*!40000 ALTER TABLE `t_mt_py_fem_frequency_responses` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_mt_py_fem_frequency_responses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_mt_py_fem_modes_responses`
--

DROP TABLE IF EXISTS `t_mt_py_fem_modes_responses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_mt_py_fem_modes_responses` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `pid` bigint DEFAULT NULL COMMENT '工程ID',
  `data_source` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '数据来源',
  `mode` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '阶次	',
  `scatter` float DEFAULT NULL COMMENT '离散度',
  `value` float DEFAULT NULL COMMENT '当前值',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='振型响应';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_mt_py_fem_modes_responses`
--

LOCK TABLES `t_mt_py_fem_modes_responses` WRITE;
/*!40000 ALTER TABLE `t_mt_py_fem_modes_responses` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_mt_py_fem_modes_responses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_mt_py_fem_parameter_candidate`
--

DROP TABLE IF EXISTS `t_mt_py_fem_parameter_candidate`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_mt_py_fem_parameter_candidate` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `pid` bigint NOT NULL COMMENT '项目ID',
  `candidate_code` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '候选参数编码',
  `candidate_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '候选参数名称',
  `keyword_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '来源关键字',
  `source_scope` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '来源作用域',
  `source_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '来源名称',
  `source_path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '解析路径',
  `scalar_value` double DEFAULT NULL COMMENT '当前数值',
  `unit` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '单位',
  `extra_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '扩展信息',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_pid_candidate_code` (`pid`,`candidate_code`) USING BTREE,
  KEY `idx_pid_keyword` (`pid`,`keyword_name`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='INP可选优化参数目录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_mt_py_fem_parameter_candidate`
--

LOCK TABLES `t_mt_py_fem_parameter_candidate` WRITE;
/*!40000 ALTER TABLE `t_mt_py_fem_parameter_candidate` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_mt_py_fem_parameter_candidate` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_mt_py_fem_parameters`
--

DROP TABLE IF EXISTS `t_mt_py_fem_parameters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_mt_py_fem_parameters` (
  `pid` int NOT NULL COMMENT '工程ID',
  `parameter` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '参数名称',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '参数描述',
  PRIMARY KEY (`pid`,`parameter`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='有限元参数配置表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_mt_py_fem_parameters`
--

LOCK TABLES `t_mt_py_fem_parameters` WRITE;
/*!40000 ALTER TABLE `t_mt_py_fem_parameters` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_mt_py_fem_parameters` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_mt_py_fem_set_catalog`
--

DROP TABLE IF EXISTS `t_mt_py_fem_set_catalog`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_mt_py_fem_set_catalog` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `pid` bigint NOT NULL COMMENT '项目ID',
  `set_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '集合名称',
  `set_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '集合类型',
  `set_scope` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '集合作用域',
  `instance_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '实例名称',
  `part_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '零件名称',
  `member_count` int NOT NULL DEFAULT '0' COMMENT '成员数量',
  `extra_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '扩展信息',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_pid_set_scope_name` (`pid`,`set_scope`,`set_type`,`set_name`,`instance_name`,`part_name`) USING BTREE,
  KEY `idx_pid_set_type` (`pid`,`set_type`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='INP集合目录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_mt_py_fem_set_catalog`
--

LOCK TABLES `t_mt_py_fem_set_catalog` WRITE;
/*!40000 ALTER TABLE `t_mt_py_fem_set_catalog` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_mt_py_fem_set_catalog` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_mt_py_fem_sets`
--

DROP TABLE IF EXISTS `t_mt_py_fem_sets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_mt_py_fem_sets` (
  `pid` bigint NOT NULL COMMENT '工程ID',
  `set_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '集合名称',
  `set_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '集合类型',
  PRIMARY KEY (`pid`,`set_name`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='有限元集合信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_mt_py_fem_sets`
--

LOCK TABLES `t_mt_py_fem_sets` WRITE;
/*!40000 ALTER TABLE `t_mt_py_fem_sets` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_mt_py_fem_sets` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_mt_static_test_data`
--

DROP TABLE IF EXISTS `t_mt_static_test_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_mt_static_test_data` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `project_id` bigint NOT NULL COMMENT '工程ID',
  `time` datetime(3) DEFAULT NULL COMMENT '时间',
  `sensor_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '传感器类型',
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '静力数据，JSONArray',
  `data_source` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '数据来源XSPT：虚实平台 LOCAL：本地上传',
  `test_measure_id` bigint NOT NULL COMMENT '试验测量id  本地上传时存文件ID',
  `proof_load` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '保载数据，时域默认-1',
  `relative_time` double DEFAULT NULL COMMENT '相对时间',
  `origin_id` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci COMMENT '原始ID',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`,`project_id`,`test_measure_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=8454 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='力学试验-静力试验数据'
/*!50100 PARTITION BY RANGE (`project_id`)
(PARTITION p0 VALUES LESS THAN (10) ENGINE = InnoDB,
 PARTITION p1 VALUES LESS THAN (20) ENGINE = InnoDB,
 PARTITION p2 VALUES LESS THAN (30) ENGINE = InnoDB,
 PARTITION p3 VALUES LESS THAN (40) ENGINE = InnoDB,
 PARTITION p4 VALUES LESS THAN (50) ENGINE = InnoDB,
 PARTITION p5 VALUES LESS THAN (60) ENGINE = InnoDB,
 PARTITION p6 VALUES LESS THAN (70) ENGINE = InnoDB,
 PARTITION p7 VALUES LESS THAN (80) ENGINE = InnoDB,
 PARTITION p8 VALUES LESS THAN (90) ENGINE = InnoDB,
 PARTITION p9 VALUES LESS THAN (100) ENGINE = InnoDB,
 PARTITION p_max VALUES LESS THAN MAXVALUE ENGINE = InnoDB) */;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_mt_static_test_data`
--

LOCK TABLES `t_mt_static_test_data` WRITE;
/*!40000 ALTER TABLE `t_mt_static_test_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_mt_static_test_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_mt_work_condition_project`
--

DROP TABLE IF EXISTS `t_mt_work_condition_project`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_mt_work_condition_project` (
  `project_id` bigint NOT NULL AUTO_INCREMENT COMMENT '工程ID',
  `work_condition_id` bigint unsigned DEFAULT NULL COMMENT '试验工况id',
  `project_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '工程名称',
  `project_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '工程类型',
  `source_project_id` bigint DEFAULT NULL COMMENT '来源工程ID 不为空则认为是创建副本导入',
  `test_modal_data_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '试验模态数据类型  REAL:实  IMAG:虚',
  `project_config` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '工程配置',
  `model_analysis_last_time` datetime DEFAULT NULL COMMENT '数据解析最后更新时间',
  `simulation_model_status` smallint DEFAULT NULL COMMENT '仿真模型状态 0:解析中 1：已解析 2：解析失败',
  `simulation_result_status` smallint DEFAULT NULL COMMENT '仿真结果状态 0:解析中 1：已解析 2：解析失败',
  `point_channel_status` smallint DEFAULT NULL COMMENT '测点通道状态 0:解析中 1：已解析 2：解析失败',
  `test_data_status` smallint DEFAULT NULL COMMENT '试验数据状态 0:解析中 1：已解析 2：解析失败',
  `space_match_status` smallint DEFAULT NULL COMMENT '空间匹配状态 1：匹配完成',
  `model_fixes_last_time` datetime DEFAULT NULL COMMENT '模型修正最后更新时间',
  `consistency_status` smallint DEFAULT NULL COMMENT '一致性分析状态 1：完成',
  `sensitivity_status` smallint DEFAULT NULL COMMENT '灵敏度分析状态 1：完成',
  `fixes_cal_status` smallint DEFAULT NULL COMMENT '修正计算状态 1：计算完成',
  `fixes_result_status` smallint DEFAULT NULL COMMENT '修正结果状态 1：修正完成',
  `analysis_file_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '解析后文件ID',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注信息',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`project_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1007 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='力学试验模块-工况工程信息';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_mt_work_condition_project`
--

LOCK TABLES `t_mt_work_condition_project` WRITE;
/*!40000 ALTER TABLE `t_mt_work_condition_project` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_mt_work_condition_project` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_odb_frame`
--

DROP TABLE IF EXISTS `t_odb_frame`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_odb_frame` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '仿真帧数据信息ID，自增主键',
  `step_time` double DEFAULT NULL COMMENT '相对时间',
  `frame` smallint DEFAULT NULL COMMENT 'frame',
  `origin_file_id` bigint DEFAULT NULL COMMENT '原始文件id',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `t_odb_displacement_origin_file_id` (`origin_file_id`) USING BTREE COMMENT '文件id索引'
) ENGINE=InnoDB AUTO_INCREMENT=875772 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='仿真帧数据信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_odb_frame`
--

LOCK TABLES `t_odb_frame` WRITE;
/*!40000 ALTER TABLE `t_odb_frame` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_odb_frame` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_op2_mode`
--

DROP TABLE IF EXISTS `t_op2_mode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_op2_mode` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT 'op2模态信息ID，自增主键',
  `mode_id` int DEFAULT NULL COMMENT '模态阶数',
  `frequency` decimal(32,10) DEFAULT NULL COMMENT '模态频率',
  `node_id` int DEFAULT NULL COMMENT '节点编号',
  `type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '类型',
  `t1` decimal(32,10) DEFAULT NULL COMMENT 'x 位移',
  `t2` decimal(32,10) DEFAULT NULL COMMENT 'y',
  `t3` decimal(32,10) DEFAULT NULL COMMENT 'z',
  `r1` decimal(32,10) DEFAULT NULL COMMENT 'rz',
  `r2` decimal(32,10) DEFAULT NULL COMMENT 'ry',
  `r3` decimal(32,10) DEFAULT NULL COMMENT 'rz',
  `origin_file_id` bigint DEFAULT NULL COMMENT '原始文件',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `t_op2_mode_origin_file_id_index` (`origin_file_id`) USING BTREE COMMENT '文件id索引'
) ENGINE=InnoDB AUTO_INCREMENT=1683945 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='op2模态信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_op2_mode`
--

LOCK TABLES `t_op2_mode` WRITE;
/*!40000 ALTER TABLE `t_op2_mode` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_op2_mode` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_op2_mode_shape`
--

DROP TABLE IF EXISTS `t_op2_mode_shape`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_op2_mode_shape` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT 'op2模态阵型信息ID，自增主键',
  `work_condition_id` bigint NOT NULL COMMENT '工况id',
  `mode_id` int NOT NULL COMMENT '模态阶数',
  `frequency` decimal(32,10) DEFAULT NULL COMMENT '模态频率',
  `damping` decimal(10,0) DEFAULT NULL COMMENT '阻尼',
  `origin_file_id` bigint DEFAULT NULL COMMENT '原始文件',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `t_op2_mode_shape_file_id_condition_id_index` (`origin_file_id`,`work_condition_id`) USING BTREE COMMENT '文件id工况id索引'
) ENGINE=InnoDB AUTO_INCREMENT=46 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='op2模态阵型信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_op2_mode_shape`
--

LOCK TABLES `t_op2_mode_shape` WRITE;
/*!40000 ALTER TABLE `t_op2_mode_shape` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_op2_mode_shape` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_outer_interface_list`
--

DROP TABLE IF EXISTS `t_outer_interface_list`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_outer_interface_list` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '外部接口主键',
  `api_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '接口地址',
  `user` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '用户',
  `data_flow` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '数据流向',
  `data_scope` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '数据范围',
  `call_relation` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '接口调用关系',
  `auth_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '认证机制',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_outer_interface_list`
--

LOCK TABLES `t_outer_interface_list` WRITE;
/*!40000 ALTER TABLE `t_outer_interface_list` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_outer_interface_list` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_parse_odb_file`
--

DROP TABLE IF EXISTS `t_parse_odb_file`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_parse_odb_file` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'odb解析后的文件主键id',
  `file_id` bigint DEFAULT NULL COMMENT '文件id',
  `displacement_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '位移文件路径',
  `temperature_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '温度文件路径',
  `stress_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '应力文件路径',
  `strain_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '应变文件路径',
  `hfl_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '热流文件路径',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT 'odb解析后的文件表主键索引'
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='odb解析后的文件信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_parse_odb_file`
--

LOCK TABLES `t_parse_odb_file` WRITE;
/*!40000 ALTER TABLE `t_parse_odb_file` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_parse_odb_file` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_plant_station`
--

DROP TABLE IF EXISTS `t_plant_station`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_plant_station` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '厂房工位信息 ID，自增主键',
  `plant_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '厂房名称',
  `model_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模型路径',
  `thumbnail` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模型缩略图路径',
  `plat_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '模型的json',
  `security_class` tinyint unsigned NOT NULL COMMENT '密级：0-公开，1-内部，2-秘密，3-机密，4绝密',
  `user_id_scope` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '知悉范围个人id，JSON类型字段，JSONArray',
  `plant_id` bigint DEFAULT NULL COMMENT '厂房id',
  `station_ids` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '工位id列表',
  `create_user_id` bigint DEFAULT NULL COMMENT '创建人',
  `update_user_id` bigint DEFAULT NULL COMMENT '修改人',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '加载信息表主键',
  UNIQUE KEY `t_plant_station_plant_name_uindex` (`plant_name`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='厂房工位信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_plant_station`
--

LOCK TABLES `t_plant_station` WRITE;
/*!40000 ALTER TABLE `t_plant_station` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_plant_station` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_point_connect`
--

DROP TABLE IF EXISTS `t_point_connect`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_point_connect` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '自增长ID',
  `work_condition_id` bigint DEFAULT NULL COMMENT '工况id',
  `tracelinenum` int DEFAULT NULL COMMENT '连接线编号',
  `entrynum` int DEFAULT NULL COMMENT '节点关系描述点个数',
  `entry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '描述点',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=241 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='测点连接关系表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_point_connect`
--

LOCK TABLES `t_point_connect` WRITE;
/*!40000 ALTER TABLE `t_point_connect` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_point_connect` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_point_select_chart`
--

DROP TABLE IF EXISTS `t_point_select_chart`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_point_select_chart` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '用户折线图选中的测点信息表 ID，自增主键',
  `user_id` bigint unsigned DEFAULT NULL COMMENT '用户ID',
  `measure_id` bigint unsigned DEFAULT NULL COMMENT '测量ID',
  `point_info` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '测点信息',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '用户折线图选中的测点信息表主键'
) ENGINE=InnoDB AUTO_INCREMENT=1268 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='用户折线图选中的测点信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_point_select_chart`
--

LOCK TABLES `t_point_select_chart` WRITE;
/*!40000 ALTER TABLE `t_point_select_chart` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_point_select_chart` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_rule_log`
--

DROP TABLE IF EXISTS `t_rule_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_rule_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '告警日志信息 ID，自增主键',
  `message` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '日志内容',
  `time` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '当前时间',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '告警日志信息表主键'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='告警日志信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_rule_log`
--

LOCK TABLES `t_rule_log` WRITE;
/*!40000 ALTER TABLE `t_rule_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_rule_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_scene_info`
--

DROP TABLE IF EXISTS `t_scene_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_scene_info` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '厂房工位信息 ID，自增主键',
  `scene_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '场景名称',
  `thumbnail` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '场景缩略图路径',
  `scene_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '场景的json',
  `plant_model_id` bigint DEFAULT NULL COMMENT '厂房模型id',
  `is_use` int DEFAULT '0' COMMENT '是否使用 有进行中的试验就被占用 0-未使用',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  `security_class` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '密级：0-内部，1-公开，2-秘密，3-机密，4绝密',
  PRIMARY KEY (`id`) USING BTREE COMMENT '加载信息表主键',
  UNIQUE KEY `t_plant_station_plant_name_uindex` (`scene_name`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=47 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='场景信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_scene_info`
--

LOCK TABLES `t_scene_info` WRITE;
/*!40000 ALTER TABLE `t_scene_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_scene_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_security_class`
--

DROP TABLE IF EXISTS `t_security_class`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_security_class` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '密级信息 ID，自增主键',
  `module` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '模块名：test-试验',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '密级名称：公开',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '密级信息表主键'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='密级信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_security_class`
--

LOCK TABLES `t_security_class` WRITE;
/*!40000 ALTER TABLE `t_security_class` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_security_class` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_sensor_type`
--

DROP TABLE IF EXISTS `t_sensor_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_sensor_type` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '传感器类型ID，自增主键',
  `type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '传感器类型',
  `child_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '子传感器类型',
  `model_id` bigint DEFAULT NULL COMMENT '模型id',
  `file_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模型url',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '传感器类型主键'
) ENGINE=InnoDB AUTO_INCREMENT=37 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='传感器类型信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_sensor_type`
--

LOCK TABLES `t_sensor_type` WRITE;
/*!40000 ALTER TABLE `t_sensor_type` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_sensor_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_simu_data`
--

DROP TABLE IF EXISTS `t_simu_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_simu_data` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '仿真数据ID，自增主键',
  `step_time` double DEFAULT NULL COMMENT '相对时间',
  `frequency` double DEFAULT NULL COMMENT '频率',
  `step_id` int DEFAULT NULL COMMENT '级数step',
  `file_id` bigint DEFAULT NULL COMMENT '仿真文件id',
  `label` bigint DEFAULT NULL COMMENT 'label',
  `data_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '数据类型 ',
  `data` double DEFAULT NULL COMMENT 'data',
  `data2` double DEFAULT NULL COMMENT 'data2',
  `data3` double DEFAULT NULL COMMENT 'data3',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '仿真数据主键'
) ENGINE=InnoDB AUTO_INCREMENT=3443 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='仿真数据信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_simu_data`
--

LOCK TABLES `t_simu_data` WRITE;
/*!40000 ALTER TABLE `t_simu_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_simu_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_simulation_file`
--

DROP TABLE IF EXISTS `t_simulation_file`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_simulation_file` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '仿真文件信息 ID，自增主键',
  `work_condition_id` bigint unsigned DEFAULT NULL COMMENT '试验工况id',
  `result_file_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '结果文件url',
  `result_file_3d_url` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '3dlite result Url',
  `model_file_3d_url` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '3dlite model Url',
  `model_file_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模型文件url',
  `result_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '结果文件名称',
  `model_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模型名称',
  `model_status` smallint DEFAULT '-1' COMMENT '模型文件解析状态：0-解析中，1-成功 2-失败',
  `excel_status` smallint DEFAULT '-1' COMMENT 'excel文件解析状态：-1未上传 0-解析中，1-成功 2-失败',
  `result_status` smallint DEFAULT '-1' COMMENT '结果文件解析状态：-1未上传 0-解析中，1-成功 2-失败',
  `excel_file_url` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `excel_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `model_error_msg` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '错误日志',
  `result_error_msg` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `excel_error_msg` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `test_type` int DEFAULT NULL COMMENT '0-热 1-静力',
  `is_use` smallint DEFAULT NULL COMMENT '0-未使用 1-已使用',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  `security_class` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '密级：0-内部，1-公开，2-秘密，3-机密，4绝密',
  PRIMARY KEY (`id`) USING BTREE COMMENT '仿真文件信息表主键'
) ENGINE=InnoDB AUTO_INCREMENT=147 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='仿真文件信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_simulation_file`
--

LOCK TABLES `t_simulation_file` WRITE;
/*!40000 ALTER TABLE `t_simulation_file` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_simulation_file` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_static_test_data`
--

DROP TABLE IF EXISTS `t_static_test_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_static_test_data` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '静力试验数据信息 ID，自增主键',
  `proof_load` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT '0' COMMENT '保载数据，时域默认-1',
  `relative_time` double DEFAULT NULL COMMENT '相对时间',
  `time` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '时间',
  `second` int DEFAULT NULL COMMENT '秒数',
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '静力数据，JSONArray',
  `test_measure_id` bigint DEFAULT NULL COMMENT '试验测量id',
  `origin_id` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '静力试验数据信息表主键',
  KEY `idx_test_measure_id` (`test_measure_id`,`relative_time`) USING BTREE,
  KEY `idx_create_time` (`create_time`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=161195 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='静力试验数据信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_static_test_data`
--

LOCK TABLES `t_static_test_data` WRITE;
/*!40000 ALTER TABLE `t_static_test_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_static_test_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_static_test_data_copy1`
--

DROP TABLE IF EXISTS `t_static_test_data_copy1`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_static_test_data_copy1` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '静力试验数据信息 ID，自增主键',
  `count_channel` int NOT NULL COMMENT '通道总数量',
  `count_stress` int NOT NULL COMMENT '应变片计算应力数量',
  `count_strain` int NOT NULL COMMENT '应变片计算应变数量',
  `count_displacement` int NOT NULL COMMENT '位移数量',
  `count_load` int NOT NULL COMMENT '载荷数量',
  `count_angle` int NOT NULL COMMENT '角度数量',
  `count_temperature` int NOT NULL COMMENT '温度数量',
  `count_u` int NOT NULL COMMENT '电压数量',
  `count_other` int NOT NULL COMMENT '其他传感器数量',
  `proof_load` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT '0' COMMENT '保载数据，时域默认-1',
  `time` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '时间',
  `second` int DEFAULT NULL COMMENT '秒数',
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '静力数据，JSONArray',
  `test_measure_id` bigint DEFAULT NULL COMMENT '试验测量id',
  `origin_id` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `relative_time` double DEFAULT NULL COMMENT '相对时间',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '静力试验数据信息表主键',
  KEY `idx_test_measure_id` (`test_measure_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=18469 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='静力试验数据信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_static_test_data_copy1`
--

LOCK TABLES `t_static_test_data_copy1` WRITE;
/*!40000 ALTER TABLE `t_static_test_data_copy1` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_static_test_data_copy1` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_static_test_data_his`
--

DROP TABLE IF EXISTS `t_static_test_data_his`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_static_test_data_his` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '静力试验历史数据信息 ID，自增主键',
  `proof_load` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT '0' COMMENT '保载数据，时域默认-1',
  `relative_time` double DEFAULT NULL COMMENT '相对时间',
  `time` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '时间',
  `second` int DEFAULT NULL COMMENT '秒数',
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '静力数据，JSONArray',
  `test_measure_id` bigint DEFAULT NULL COMMENT '试验测量id',
  `origin_id` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '静力试验历史数据信息表主键',
  KEY `idx_test_measure_id` (`test_measure_id`,`relative_time`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=46632 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='静力试验历史数据信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_static_test_data_his`
--

LOCK TABLES `t_static_test_data_his` WRITE;
/*!40000 ALTER TABLE `t_static_test_data_his` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_static_test_data_his` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_station_info`
--

DROP TABLE IF EXISTS `t_station_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_station_info` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '工位信息主键id',
  `station_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '工位名称',
  `model_id` bigint DEFAULT NULL COMMENT '工位原始模型id',
  `number` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '厂房编号',
  `scene_id` bigint DEFAULT NULL COMMENT '场景id',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `create_by` bigint DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '文件信息表主键索引'
) ENGINE=InnoDB AUTO_INCREMENT=155 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='工位信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_station_info`
--

LOCK TABLES `t_station_info` WRITE;
/*!40000 ALTER TABLE `t_station_info` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_station_info` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_stpt_actuator`
--

DROP TABLE IF EXISTS `t_stpt_actuator`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_stpt_actuator` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键编号',
  `actuator_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '作动筒编号',
  `model_id` bigint DEFAULT NULL COMMENT '所属模型id，对应模型参数表主键',
  `coord_x` double DEFAULT NULL COMMENT '贮箱坐标系X坐标',
  `coord_y` double DEFAULT NULL COMMENT '贮箱坐标系Y坐标',
  `coord_z` double DEFAULT NULL COMMENT '贮箱坐标系Z坐标',
  `creator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updater` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_actuator_no` (`actuator_no`) USING BTREE,
  KEY `idx_model_id` (`model_id`) USING BTREE,
  KEY `idx_create_time` (`create_time`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=2036740154118403051 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='作动筒表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_stpt_actuator`
--

LOCK TABLES `t_stpt_actuator` WRITE;
/*!40000 ALTER TABLE `t_stpt_actuator` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_stpt_actuator` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_stpt_actuator_data`
--

DROP TABLE IF EXISTS `t_stpt_actuator_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_stpt_actuator_data` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键编号',
  `point_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '测点id',
  `load_force` double DEFAULT NULL COMMENT '加载力（轴向力），单位：牛顿(N)或千牛(kN)',
  `direction` tinyint DEFAULT NULL COMMENT '力的方向：+1 伸出，-1 缩回',
  `pressure` double DEFAULT NULL COMMENT '液压/气压，单位：MPa 或 psi',
  `creator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updater` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否删除',
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '批次号',
  `test_measure_id` bigint DEFAULT NULL COMMENT '试验测量id(t_test_measurement.id)',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_actuator_id` (`point_id`) USING BTREE,
  KEY `idx_test_measure_id` (`test_measure_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=2117446818801573938 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='作动筒数据表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_stpt_actuator_data`
--

LOCK TABLES `t_stpt_actuator_data` WRITE;
/*!40000 ALTER TABLE `t_stpt_actuator_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_stpt_actuator_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_stpt_dic_data`
--

DROP TABLE IF EXISTS `t_stpt_dic_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_stpt_dic_data` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `model_id` bigint NOT NULL COMMENT '所屬模型',
  `x` double NOT NULL COMMENT '贮箱/模型坐标系 X',
  `y` double NOT NULL COMMENT '贮箱/模型坐标系 Y',
  `z` double NOT NULL COMMENT '贮箱/模型坐标系 Z',
  `displacement_x` double NOT NULL COMMENT '该点处 X 方向插值位移量',
  `displacement_y` double NOT NULL COMMENT '该点处 Y 方向插值位移量',
  `displacement_z` double NOT NULL COMMENT '该点处 Z 方向插值位移量',
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '批次号',
  `test_measure_id` bigint DEFAULT NULL COMMENT '试验测量id(t_test_measurement.id)',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `stressxx` double DEFAULT NULL COMMENT 'X方向正应力oxx',
  `stressyy` double DEFAULT NULL COMMENT 'Y方向正应力oyy',
  `stresszz` double DEFAULT NULL COMMENT 'Z方向正应力ozz',
  `stressxy` double DEFAULT NULL COMMENT 'XY方向剪应力txy',
  `stressyz` double DEFAULT NULL COMMENT 'YZ方向剪应力Tyz',
  `stressxz` double DEFAULT NULL COMMENT 'XZ万向剪应力txz',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_batch_no` (`batch_no`) USING BTREE,
  KEY `idx_test_measure_id` (`test_measure_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1081 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='DIC数据';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_stpt_dic_data`
--

LOCK TABLES `t_stpt_dic_data` WRITE;
/*!40000 ALTER TABLE `t_stpt_dic_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_stpt_dic_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_stpt_model_measuring_point`
--

DROP TABLE IF EXISTS `t_stpt_model_measuring_point`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_stpt_model_measuring_point` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `model_id` bigint DEFAULT NULL,
  `measuring_point_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1053 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='模型测点关联';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_stpt_model_measuring_point`
--

LOCK TABLES `t_stpt_model_measuring_point` WRITE;
/*!40000 ALTER TABLE `t_stpt_model_measuring_point` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_stpt_model_measuring_point` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_stpt_model_param`
--

DROP TABLE IF EXISTS `t_stpt_model_param`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_stpt_model_param` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '模型编号',
  `model_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '模型名称',
  `model_type` int DEFAULT NULL COMMENT '模型类型 1:单体贮箱 2：共底贮箱',
  `cylinder_radius` double NOT NULL COMMENT '圆柱半径',
  `upper_base_height` double NOT NULL COMMENT '上底座高度',
  `lower_base_height` double NOT NULL COMMENT '下底座高度',
  `upper_lid_height` double NOT NULL COMMENT '上盖子高度',
  `lower_lid_height` double NOT NULL COMMENT '下盖子高度',
  `cylinder_height` double NOT NULL COMMENT '圆柱高度',
  `lower_cylinder_height` double DEFAULT NULL COMMENT '下贮箱圆柱高度',
  `common_base_type` int DEFAULT NULL COMMENT '共底类型 1：上共底 2：下共底',
  `common_base_arc_height` double DEFAULT NULL COMMENT '共底弧高',
  `base_color` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '底座颜色',
  `show_lower_base` bit(1) NOT NULL DEFAULT b'1' COMMENT '下底座是否显示',
  `show_upper_base` bit(1) NOT NULL DEFAULT b'1' COMMENT '上底座是否显示',
  `in_use` bit(1) NOT NULL DEFAULT b'0' COMMENT '当前正在使用：标识当前选中并正在使用的模型',
  `creator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updater` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否删除',
  `axial_zero_point` double DEFAULT NULL COMMENT '轴向0点',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_model_name` (`model_name`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=2036642348158448628 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='模型表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_stpt_model_param`
--

LOCK TABLES `t_stpt_model_param` WRITE;
/*!40000 ALTER TABLE `t_stpt_model_param` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_stpt_model_param` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_stpt_model_work_condition`
--

DROP TABLE IF EXISTS `t_stpt_model_work_condition`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_stpt_model_work_condition` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `model_id` bigint NOT NULL COMMENT '模型id(t_stpt_model_param.id)',
  `work_condition_id` bigint NOT NULL COMMENT '工况id(A项目)',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `uk_work_condition_id` (`work_condition_id`) USING BTREE,
  KEY `idx_model_id` (`model_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='模型-工况关联（一工况一模型）';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_stpt_model_work_condition`
--

LOCK TABLES `t_stpt_model_work_condition` WRITE;
/*!40000 ALTER TABLE `t_stpt_model_work_condition` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_stpt_model_work_condition` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_stpt_point_ae_data`
--

DROP TABLE IF EXISTS `t_stpt_point_ae_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_stpt_point_ae_data` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `x` double NOT NULL COMMENT '贮箱/模型坐标系 X',
  `y` double NOT NULL COMMENT '贮箱/模型坐标系 Y',
  `z` double NOT NULL COMMENT '贮箱/模型坐标系 Z',
  `data` double NOT NULL COMMENT '数据',
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '批次号',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `point_id` bigint DEFAULT NULL COMMENT '测点ID',
  `test_measure_id` bigint DEFAULT NULL COMMENT '试验测量id(t_test_measurement.id)',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_batch_no` (`batch_no`) USING BTREE,
  KEY `idx_test_measure_id` (`test_measure_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1121 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='测点声发射数据';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_stpt_point_ae_data`
--

LOCK TABLES `t_stpt_point_ae_data` WRITE;
/*!40000 ALTER TABLE `t_stpt_point_ae_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_stpt_point_ae_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_stpt_point_displacement_data`
--

DROP TABLE IF EXISTS `t_stpt_point_displacement_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_stpt_point_displacement_data` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `x` double NOT NULL COMMENT '贮箱/模型坐标系 X',
  `y` double NOT NULL COMMENT '贮箱/模型坐标系 Y',
  `z` double NOT NULL COMMENT '贮箱/模型坐标系 Z',
  `displacement_x` double NOT NULL COMMENT '该点处 X 方向插值位移量（单位与传感器一致，通常为 mm）',
  `displacement_y` double NOT NULL COMMENT '该点处 Y 方向插值位移量（单位与传感器一致，通常为 mm）',
  `displacement_z` double NOT NULL COMMENT '该点处 Z 方向插值位移量（单位与传感器一致，通常为 mm）',
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '批次号',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `point_id` bigint DEFAULT NULL COMMENT '测点ID',
  `test_measure_id` bigint DEFAULT NULL COMMENT '试验测量id(t_test_measurement.id)',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_batch_no` (`batch_no`) USING BTREE,
  KEY `idx_test_measure_id` (`test_measure_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=2040365980743069867 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='测点位移数据';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_stpt_point_displacement_data`
--

LOCK TABLES `t_stpt_point_displacement_data` WRITE;
/*!40000 ALTER TABLE `t_stpt_point_displacement_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_stpt_point_displacement_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_stpt_point_fiber_data`
--

DROP TABLE IF EXISTS `t_stpt_point_fiber_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_stpt_point_fiber_data` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `x` double NOT NULL COMMENT '贮箱/模型坐标系 X',
  `y` double NOT NULL COMMENT '贮箱/模型坐标系 Y',
  `z` double NOT NULL COMMENT '贮箱/模型坐标系 Z',
  `data` double NOT NULL COMMENT '数据',
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '批次号',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `point_id` bigint DEFAULT NULL COMMENT '测点ID',
  `test_measure_id` bigint DEFAULT NULL COMMENT '试验测量id(t_test_measurement.id)',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_batch_no` (`batch_no`) USING BTREE,
  KEY `idx_test_measure_id` (`test_measure_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=1134 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='测点光纤数据';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_stpt_point_fiber_data`
--

LOCK TABLES `t_stpt_point_fiber_data` WRITE;
/*!40000 ALTER TABLE `t_stpt_point_fiber_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_stpt_point_fiber_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_stpt_point_liquid_data`
--

DROP TABLE IF EXISTS `t_stpt_point_liquid_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_stpt_point_liquid_data` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键编号',
  `level_height` double NOT NULL COMMENT '液位高度',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '批次号',
  `point_id` bigint DEFAULT NULL COMMENT '测点ID',
  `test_measure_id` bigint DEFAULT NULL COMMENT '试验测量id(t_test_measurement.id)',
  `from_temperature` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否由温度推算：1是 0否（仅标记，无业务用途）',
  `x` double NOT NULL COMMENT '贮箱/模型坐标系 X',
  `y` double NOT NULL COMMENT '贮箱/模型坐标系 Y',
  `z` double NOT NULL COMMENT '贮箱/模型坐标系 Z',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_test_measure_id` (`test_measure_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=3005 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='液位传感器数据表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_stpt_point_liquid_data`
--

LOCK TABLES `t_stpt_point_liquid_data` WRITE;
/*!40000 ALTER TABLE `t_stpt_point_liquid_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_stpt_point_liquid_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_stpt_point_temperature_data`
--

DROP TABLE IF EXISTS `t_stpt_point_temperature_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_stpt_point_temperature_data` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `x` double NOT NULL COMMENT '贮箱/模型坐标系 X',
  `y` double NOT NULL COMMENT '贮箱/模型坐标系 Y',
  `z` double NOT NULL COMMENT '贮箱/模型坐标系 Z',
  `temperature` double NOT NULL COMMENT '温度',
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '批次号',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `point_id` bigint DEFAULT NULL COMMENT '测点ID',
  `test_measure_id` bigint DEFAULT NULL COMMENT '试验测量id(t_test_measurement.id)',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `idx_batch_no` (`batch_no`) USING BTREE,
  KEY `idx_test_measure_id` (`test_measure_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=182216 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='测点温度数据';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_stpt_point_temperature_data`
--

LOCK TABLES `t_stpt_point_temperature_data` WRITE;
/*!40000 ALTER TABLE `t_stpt_point_temperature_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_stpt_point_temperature_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_sys_log`
--

DROP TABLE IF EXISTS `t_sys_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_sys_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '系统日志信息自增主键',
  `user_id` bigint unsigned NOT NULL COMMENT '操作用户 ID',
  `log_type` tinyint unsigned NOT NULL DEFAULT '0' COMMENT '日志类型：0-普通日志，1-系统日志',
  `user_type` tinyint DEFAULT NULL COMMENT '用户类型：0-普通用户，1-系统管理员，2-安全保密员，3-安全审计员',
  `log_title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '日志标题',
  `log_level` tinyint unsigned NOT NULL DEFAULT '0' COMMENT '日志等级：0-info/1-warning/2-error',
  `log_system` tinyint unsigned NOT NULL DEFAULT '0' COMMENT '日志平台：0-管理/1-未知',
  `request_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '请求类型',
  `request_ip` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '请求主机 IP 地址',
  `request_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '请求地址',
  `request_header` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '请求头',
  `http_method` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '请求方法',
  `parameter` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '请求参数',
  `response_value` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '返回值',
  `response_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '状态码',
  `response_message` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '返回信息',
  `start_time` datetime NOT NULL COMMENT '操作开始时间',
  `end_time` datetime NOT NULL COMMENT '操作结束时间',
  `execute_time` bigint NOT NULL COMMENT '执行消耗时间',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `is_deleted` tinyint unsigned NOT NULL DEFAULT '0' COMMENT '是否删除：0-否/1-是',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `t_sys_log_user_id` (`user_id`) USING BTREE COMMENT '操作用户 ID 索引',
  KEY `t_sys_log_log_title` (`log_title`) USING BTREE COMMENT '日志标题 索引',
  KEY `t_sys_log_request_ip` (`request_ip`) USING BTREE COMMENT '请求主机 IP 地址索引',
  KEY `t_sys_log_http_method` (`http_method`) USING BTREE COMMENT '请求方法索引',
  KEY `t_sys_log_response_code` (`response_code`) USING BTREE COMMENT '状态码索引'
) ENGINE=InnoDB AUTO_INCREMENT=552 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='系统日志信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_sys_log`
--

LOCK TABLES `t_sys_log` WRITE;
/*!40000 ALTER TABLE `t_sys_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_sys_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_sys_permission`
--

DROP TABLE IF EXISTS `t_sys_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_sys_permission` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '系统权限信息自增主键',
  `permission_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '权限名称',
  `permission_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '权限可访问的 URL',
  `module` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '模块',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  `delete_flag` smallint DEFAULT NULL COMMENT '是否删除',
  `version` int DEFAULT NULL COMMENT '版本号',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `t_sys_permission_permission_url` (`permission_url`) USING BTREE COMMENT '系统权限URL唯一限制'
) ENGINE=InnoDB AUTO_INCREMENT=842 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='系统权限信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_sys_permission`
--

LOCK TABLES `t_sys_permission` WRITE;
/*!40000 ALTER TABLE `t_sys_permission` DISABLE KEYS */;
INSERT INTO `t_sys_permission` VALUES (452,'清理审计日志消息表列表','/platform/posture/auditMsg/list','清理审计日志消息表接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(453,'清理审计日志消息表列表-前五条','/platform/posture/auditMsg/listOther','清理审计日志消息表接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(454,'审核用户消息表列表-待审核','/platform/posture/userMsg/auditList','审核用户消息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(455,'审核消息-0同意/1拒绝','/platform/posture/userMsg/auditMsg','审核用户消息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(456,'删除审核用户消息表','/platform/posture/userMsg/delete','审核用户消息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(457,'审核用户消息表分页','/platform/posture/userMsg/page','审核用户消息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(458,'新增部门信息','/platform/system/department/add','部门信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(459,'删除部门信息','/platform/system/department/delete','部门信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(460,'查询部门信息列表','/platform/system/department/list','部门信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(461,'查询部门信息分页列表','/platform/system/department/page','部门信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(462,'获取部门列表(树形)','/platform/system/department/treeList','部门信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(463,'修改部门信息','/platform/system/department/update','部门信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(464,'登录','/platform/system/login/doLogin','系统登录接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(465,'查询登录状态','/platform/system/login/isLogin','系统登录接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(466,'退出登录','/platform/system/login/logout','系统登录接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(467,'pin码错误','/platform/system/login/pinError','系统登录接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(468,'查询token信息','/platform/system/login/tokenInfo','系统登录接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(469,'导出日志报告','/platform/system/sysLog/exportReport','系统日志信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(470,'查询系统权限信息列表','/platform/system/sysPermission/list','系统权限信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(471,'新增系统角色信息','/platform/system/sysRole/add','系统角色信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(472,'删除系统角色信息','/platform/system/sysRole/delete','系统角色信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(473,'根据角色id获取角色信息','/platform/system/sysRole/getRoleById','系统角色信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(474,'查询系统角色信息分页列表','/platform/system/sysRole/page','系统角色信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(475,'修改系统角色信息','/platform/system/sysRole/update','系统角色信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(476,'新增人员信息','/platform/system/user/add','人员信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(477,'删除人员信息','/platform/system/user/delete','人员信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(478,'根据人员id获取人员信息','/platform/system/user/getUserById','人员信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(479,'获取当前登录用户信息','/platform/system/user/getUserInfo','人员信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(480,'根据部门id获取人员信息','/platform/system/user/getUsersByDeptId','人员信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(481,'获取人员列表','/platform/system/user/list','人员信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(482,'查询人员信息分页列表','/platform/system/user/page','人员信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(483,'修改人员信息','/platform/system/user/update','人员信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(484,' 根据 ID 列表批量查询数据','/platform/system/user/user/queryBatchByUserIds','人员信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(485,'解锁用户','/platform/system/user/user/updateUserStatus','人员信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(486,'新增算法信息','/platform/tests/algorithmInfo/add','算法信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(487,'执行算法','/platform/tests/algorithmInfo/call','算法信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(488,'删除算法信息','/platform/tests/algorithmInfo/delete','算法信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(489,'查询算法信息列表','/platform/tests/algorithmInfo/list','算法信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(490,'查询算法信息分页列表','/platform/tests/algorithmInfo/page','算法信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(491,'偏差分析','/platform/tests/algorithmInfo/varianceAnalysis','算法信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(492,'删除归档信息','/platform/tests/archive/delete','模型归档信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(493,'查询模型归档列表','/platform/tests/archive/listByType','模型归档信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(494,'上传归档文件','/platform/tests/archive/uploadArchive','模型归档信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(495,'获取折线图数据','/platform/tests/assess/history/getChartData','智能评估接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(496,'获取级数折线图数据','/platform/tests/assess/history/getHoldChartData','智能评估接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(497,'根据文件id获取表格测点信息','/platform/tests/assess/history/getPointDataByFileId','智能评估接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(498,'获取本次试验时长','/platform/tests/assess/history/getTime','智能评估接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(499,'查询仿真文件信息列表','/platform/tests/assess/history/simuList','智能评估接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(500,'试验回放','/platform/tests/assess/playback','智能评估接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(501,'试验回放-停止','/platform/tests/assess/playbackStop','智能评估接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(502,'日志分页查询','/platform/tests/auditLogGm/page','日志接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(503,'根据工况查询通道信息','/platform/tests/channelInfo/getChanelInfoByConditionId','通道信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(504,'根据工况查询测点信息','/platform/tests/channelInfo/getPointInfoByConditionId','通道信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(505,'新增工况-名称','/platform/tests/home/addName','首页接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(506,'创建工况副本','/platform/tests/home/copyCondition','首页接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(507,'删除','/platform/tests/home/delete','首页接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(508,'获取首页树形结构-试验、工况两级','/platform/tests/home/getHomeTree','首页接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(509,'获取试验列表','/platform/tests/home/getTestList','首页接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(510,'首页树形-根据key获取详情','/platform/tests/home/getTreeByKey','首页接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(511,'获取首页树形结构-试验工况','/platform/tests/home/getTreeByWorkTestId','首页接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(512,'获取最新实时日志','/platform/tests/home/log','首页接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(513,'更新工况状态 1-完成 0-处理中','/platform/tests/home/updateConditionStatus','首页接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(514,'更新试验状态 1-完成 0-处理中','/platform/tests/home/updateTestStatus','首页接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(515,'新增问题反馈','/platform/tests/issueFeedback/add','问题反馈信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(516,'删除','/platform/tests/issueFeedback/delete','问题反馈信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(517,'分页','/platform/tests/issueFeedback/page','问题反馈信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(518,'修改','/platform/tests/issueFeedback/update','问题反馈信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(519,'导出测点的试验和仿真数据','/platform/tests/measuringPointInfo/exportPointTestAndSimu','测点信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(520,'获取测点的仿真曲线图','/platform/tests/measuringPointInfo/getPointSimu','测点信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(521,'根据工况id查询测点信息列表','/platform/tests/measuringPointInfo/list','测点信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(522,'根据 ID 列表批量查询测点数据','/platform/tests/measuringPointInfo/queryBatchByIds','测点信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(523,'用户选择测点','/platform/tests/measuringPointInfo/selectedMeasurePoints','测点信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(524,'获取静力表格历史数据','/platform/tests/measuringPointInfo/static/listByMeasurementId','测点信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(525,'获取静力最新一包时域表格数据','/platform/tests/measuringPointInfo/static/listTimeByMeasurementId','测点信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(526,'获取选中测点的历史数据','/platform/tests/measuringPointInfo/userSelectedPointsWeb','测点信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(527,'根据文件id获取url','/platform/tests/modal/getUnvUrlById','模态接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(528,'获取中台unv文件列表','/platform/tests/modal/getZTUnv','模态接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(529,'获取节点和频率列表','/platform/tests/modal/nodeAndFrequencyList','模态接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(530,'选择测点绘制曲线','/platform/tests/modal/selectNode','模态接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(531,'选择测点绘制曲线(多选)','/platform/tests/modal/selectNodes','模态接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(532,'上传模态unv文件,返回表格数据','/platform/tests/modal/uploadUnvFile','模态接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(533,'新增模型信息','/platform/tests/modelInfo/add','模型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(534,'选择模型历史文件的使用版本','/platform/tests/modelInfo/chooseModelFileVersion','模型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(535,'删除模型信息','/platform/tests/modelInfo/delete','模型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(536,'获取模型信息','/platform/tests/modelInfo/getModelById','模型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(537,'查询模型标签信息列表','/platform/tests/modelInfo/labelList','模型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(538,'查询模型信息列表','/platform/tests/modelInfo/list','模型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(539,'查询模型信息列表','/platform/tests/modelInfo/listByType','模型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(540,'模型轻量化','/platform/tests/modelInfo/modelLight','模型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(541,'查询模型信息分页列表','/platform/tests/modelInfo/page','模型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(542,'修改模型信息','/platform/tests/modelInfo/update','模型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(543,'上传模型','/platform/tests/modelInfo/uploadModel','模型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(544,'外部接口新增','/platform/tests/outerInterfaceList/add','接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(545,'外部接口删除','/platform/tests/outerInterfaceList/delete','接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(546,'外部接口列表分页','/platform/tests/outerInterfaceList/page','接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(547,'外部接口修改','/platform/tests/outerInterfaceList/update','接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(548,'新增','/platform/tests/plantStation/add','厂房工位信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(549,'删除','/platform/tests/plantStation/delete','厂房工位信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(550,'列表','/platform/tests/plantStation/list','厂房工位信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(551,'分页','/platform/tests/plantStation/page','厂房工位信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(552,'修改','/platform/tests/plantStation/update','厂房工位信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(553,'新增','/platform/tests/pointSelectChart/add','用户折线图选中的测点信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(554,'查询用户图标选中的测点','/platform/tests/pointSelectChart/get','用户折线图选中的测点信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(555,'生成图片','/platform/tests/report/generateImage','报告接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(556,'生成ppt','/platform/tests/report/generatePPT','报告接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(557,'获取仿真变量、零件信息和装配关系','/platform/tests/report/getInfo','报告接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(558,'新增','/platform/tests/sceneInfo/add','场景信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(559,'删除','/platform/tests/sceneInfo/delete','场景信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(560,'列表','/platform/tests/sceneInfo/list','场景信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(561,'修改','/platform/tests/sceneInfo/update','场景信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(562,'获取测点选择传感器类型列表','/platform/tests/sensorType/list','传感器类型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(563,'test','/platform/tests/sftp/test','传感器类型信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(564,'query','/platform/tests/sq/query','数巧测试接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(565,'新增','/platform/tests/testArticle/add','装配方案信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(566,'删除','/platform/tests/testArticle/delete','装配方案信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(567,'列表','/platform/tests/testArticle/list','装配方案信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(568,'分页','/platform/tests/testArticle/page','装配方案信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(569,'修改','/platform/tests/testArticle/update','装配方案信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(570,'新增试验代号维护信息','/platform/tests/testCode/add','试验代号维护信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(571,'删除试验代号维护信息','/platform/tests/testCode/delete','试验代号维护信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(572,'查询试验代号','/platform/tests/testCode/get','试验代号维护信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(573,'查询试验代号维护信息列表','/platform/tests/testCode/list','试验代号维护信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(574,'查询试验代号维护信息分页列表','/platform/tests/testCode/page','试验代号维护信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(575,'修改试验代号维护信息','/platform/tests/testCode/update','试验代号维护信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(576,'新增','/platform/tests/testMeasurement/add','试验测量信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(577,'删除测量和试验数据','/platform/tests/testMeasurement/deleteMeasurementData','试验测量信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(578,'删除测量和试验数据','/platform/tests/testMeasurement/deleteMeasurementDataTest','试验测量信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(579,'删除工况以及下面的测量和试验数据','/platform/tests/testMeasurement/deleteWorkConditionData','试验测量信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(580,'获取数巧url','/platform/tests/testMeasurement/get3dLiteUrl','试验测量信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(581,'根据id获取信息','/platform/tests/testMeasurement/getById','试验测量信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(582,'获取首页树形结构-试验测量','/platform/tests/testMeasurement/getTreeByWorkConditionId','试验测量信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(583,'根据工况id获取测量列表','/platform/tests/testMeasurement/listByWorkConditionId','试验测量信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(584,'开始或结束试验','/platform/tests/testMeasurement/startOrEndTest','试验测量信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(585,'修改','/platform/tests/testMeasurement/update','试验测量信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(586,'批量新增或更新测点信息，静热试验也新增通道','/platform/tests/testWorkCondition/batchInsertOrUpdateBatchPoint','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(587,'选择仿真文件的使用版本','/platform/tests/testWorkCondition/chooseSimuModel','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(588,'删除仿真文件','/platform/tests/testWorkCondition/deleteSimulationFile','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(589,'导出excel','/platform/tests/testWorkCondition/exportExcel','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(590,'新增探针','/platform/tests/testWorkCondition/genProbeByPos','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(591,'预览工况','/platform/tests/testWorkCondition/getConditionById','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(592,'获取图片','/platform/tests/testWorkCondition/getImage','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(593,'从试验中获取测点','/platform/tests/testWorkCondition/getPointFromData','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(594,'获取工况下的试验件列表-copy用','/platform/tests/testWorkCondition/getProductList','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(595,'查询工况下的级别关系','/platform/tests/testWorkCondition/getRalation','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(596,'获取测点的仿真相关信息','/platform/tests/testWorkCondition/getSimulationDataPage','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(597,'根据工况id获取仿真文件列表','/platform/tests/testWorkCondition/getSimulationFileById','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(598,'获取每步状态','/platform/tests/testWorkCondition/getStepStatus','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(599,'新增仿真文件条目','/platform/tests/testWorkCondition/insertItem','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(600,'根据试验代号查询工况列表','/platform/tests/testWorkCondition/listByTestId','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(601,'测点与仿真匹配','/platform/tests/testWorkCondition/matchPoint','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(602,'试验场景搭建信息、基本信息更新','/platform/tests/testWorkCondition/update','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(603,'更新仿真文件备注','/platform/tests/testWorkCondition/updateSimulation','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(604,'工况上传级数文件','/platform/tests/testWorkCondition/uploadConditionFile','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(605,'上传测点Excel','/platform/tests/testWorkCondition/uploadExcel','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(606,'上传仿真文件 分片上传','/platform/tests/testWorkCondition/uploadSimulationBigFile','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(607,'上传仿真文件','/platform/tests/testWorkCondition/uploadSimulationFile','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(608,'工况上传二维压缩包文件','/platform/tests/testWorkCondition/uploadTwoDimension','试验工况信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(609,'新增','/platform/tests/tools/add','实用工具信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(610,'删除','/platform/tests/tools/delete','实用工具信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(611,'分页','/platform/tests/tools/page','实用工具信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(612,'修改','/platform/tests/tools/update','实用工具信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(613,'新增用户模板信息','/platform/tests/userTemplate/add','用户模板信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(614,'获取用户模板信息','/platform/tests/userTemplate/get','用户模板信息接口',NULL,NULL,'2026-07-06 14:02:16',NULL,NULL,NULL,NULL),(615,'控制台日志查询服务','/platform/tests/mt/common/consoleLogQry','力学试验公共接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(616,'获取左侧菜单栏','/platform/tests/mt/common/leftMeumJsonQry','力学试验公共接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(617,'模型计算公共调用接口','/platform/tests/mt/common/modelUpdCal','力学试验公共接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(618,'获取左侧菜单栏表格数据','/platform/tests/mt/common/mtLeftMeumTableQry','力学试验公共接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(619,'获取测点列表','/platform/tests/mt/common/pointList','力学试验公共接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(620,'一致性评价/单元匹配删除','/platform/tests/mt/consistency/table/elementPointMatchDel','力学一致性评价表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(621,'一致性评价/单元匹配更新','/platform/tests/mt/consistency/table/elementPointMatchUpd','力学一致性评价表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(622,'一致性评价/节点测点匹配删除','/platform/tests/mt/consistency/table/nodePointMatchDel','力学一致性评价表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(623,'一致性评价/节点测点匹配更新','/platform/tests/mt/consistency/table/nodePointMatchUpd','力学一致性评价表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(624,'本地上传大文件解析','/platform/tests/mt/dataAnalysis/bigUpload','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(625,'文件列表本地上传文件解析','/platform/tests/mt/dataAnalysis/fileListUpload','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(626,'本地上传文件分页列表','/platform/tests/mt/dataAnalysis/localFilePageList','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(627,'模型文件计算接口','/platform/tests/mt/dataAnalysis/modelFileCal','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(628,'测点通道列表数据导出','/platform/tests/mt/dataAnalysis/pointChannelExport','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(629,'测点通道列表数据导入','/platform/tests/mt/dataAnalysis/pointChannelImport','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(630,'预览测点通道列表','/platform/tests/mt/dataAnalysis/pointChannelPreview','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(631,'获取虚实平台文件上传接口','/platform/tests/mt/dataAnalysis/tvsFileAnalysisUpload','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(632,'从虚实平台获取文件分页列表','/platform/tests/mt/dataAnalysis/tvsFilePageList','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(633,'获取虚实平台试验数据导入','/platform/tests/mt/dataAnalysis/tvsTestDataImport','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(634,'从虚实平台获取试验数据列表','/platform/tests/mt/dataAnalysis/tvsTestDataList','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(635,'本地上传文件解析','/platform/tests/mt/dataAnalysis/upload','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(636,'中台文件分页列表','/platform/tests/mt/dataAnalysis/ztFilePageList','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(637,'中台上传文件解析','/platform/tests/mt/dataAnalysis/ztUpload','力学试验数据解析接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(638,'一致性分析/模型匹配/匹配定义','/platform/tests/mt/modelUpd/consistency/parametersTypeQry','力学试验模型修正/一致性分析',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(639,'灵敏度分析/管理参数删除','/platform/tests/mt/modelUpd/sensitivity/manageParameterDel','力学试验模型修正/灵敏度分析',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(640,'灵敏度分析/管理参数或左侧菜单栏参数选择','/platform/tests/mt/modelUpd/sensitivity/manageParameterQry','力学试验模型修正/灵敏度分析',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(641,'灵敏度分析/管理参数更新','/platform/tests/mt/modelUpd/sensitivity/manageParameterUpd','力学试验模型修正/灵敏度分析',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(642,'灵敏度分析/管理响应删除','/platform/tests/mt/modelUpd/sensitivity/manageResponseDel','力学试验模型修正/灵敏度分析',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(643,'灵敏度分析/管理响应或左侧菜单栏响应选择','/platform/tests/mt/modelUpd/sensitivity/manageResponseQry','力学试验模型修正/灵敏度分析',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(644,'灵敏度分析/管理响应更新','/platform/tests/mt/modelUpd/sensitivity/manageResponseUpd','力学试验模型修正/灵敏度分析',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(645,'灵敏度分析/模态修正添加响应','/platform/tests/mt/modelUpd/sensitivity/modalResponseAdd','力学试验模型修正/灵敏度分析',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(646,'灵敏度分析添加参数/参数类型列表','/platform/tests/mt/modelUpd/sensitivity/parametersTypeQry','力学试验模型修正/灵敏度分析',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(647,'灵敏度分析/添加响应','/platform/tests/mt/modelUpd/sensitivity/responseAdd','力学试验模型修正/灵敏度分析',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(648,'灵敏度分析添加参数/参数范围列表','/platform/tests/mt/modelUpd/sensitivity/setsScopeQry','力学试验模型修正/灵敏度分析',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(649,'PBS挡板token信息','/platform/tests/mt/pbs/baffle/api/Service6/pas/restservice/applications/dynamicappdef','PBS挡板接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(650,'PBS创建任务','/platform/tests/mt/pbs/baffle/api/Service6/pas/restservice/files/dir/create','PBS挡板接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(651,'PBS文件下载','/platform/tests/mt/pbs/baffle/api/Service6/pas/restservice/files/download','PBS挡板接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(652,'PBS获取变量信息','/platform/tests/mt/pbs/baffle/api/Service6/pas/restservice/files/expandvars','PBS挡板接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(653,'PBS文件是否存在','/platform/tests/mt/pbs/baffle/api/Service6/pas/restservice/files/file/exists','PBS挡板接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(654,'PBS查询文件列表','/platform/tests/mt/pbs/baffle/api/Service6/pas/restservice/files/file/list','PBS挡板接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(655,'PBS上传文件','/platform/tests/mt/pbs/baffle/api/Service6/pas/restservice/files/upload','PBS挡板接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(656,'PBS提交任务参数','/platform/tests/mt/pbs/baffle/api/Service6/pas/restservice/jobs','PBS挡板接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(657,'PBS挡板token信息','/platform/tests/mt/pbs/baffle/api/ams/aaservice/authn/oauth2/token','PBS挡板接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(658,'PBS挡板任务队列信息信息','/platform/tests/mt/pbs/baffle/api/storage/jobs/query','PBS挡板接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(659,'PBS获取任务信息','/platform/tests/mt/pbs/baffle/api/storage/jobs/{jobId}','PBS挡板接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(660,'PBS应用模版信息','/platform/tests/mt/pbs/dynamicappdef','PBS接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(661,'PBS任务队列信息','/platform/tests/mt/pbs/jobsQry','PBS接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(662,'添加工程信息','/platform/tests/mt/project/add','力学试验工程信息接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(663,'删除工程信息','/platform/tests/mt/project/del','力学试验工程信息接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(664,'获取工程信息','/platform/tests/mt/project/info','力学试验工程信息接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(665,'工程信息列表分页查询','/platform/tests/mt/project/pageList','力学试验工程信息接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(666,'更新工程信息','/platform/tests/mt/project/upd','力学试验工程信息接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(667,'代理服务','/platform/tests/mt/proxy/**','力学试验代理服务接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(668,'代理服务','/platform/tests/mt/proxy/stream/**','力学试验代理服务接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(669,'仿真模型/更新几何属性梁单元','/platform/tests/mt/simuModel/table/beamUpd','力学试验仿真模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(670,'仿真模型/边界条件查询服务','/platform/tests/mt/simuModel/table/boundaryQry','力学试验仿真模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(671,'仿真模型/更新边界条件','/platform/tests/mt/simuModel/table/boundaryUpd','力学试验仿真模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(672,'仿真模型/几何属性查询服务','/platform/tests/mt/simuModel/table/geometryQry','力学试验仿真模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(673,'仿真模型/更新材料属性各向同性材料','/platform/tests/mt/simuModel/table/isotropicUpd','力学试验仿真模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(674,'仿真模型/材料属性查询服务','/platform/tests/mt/simuModel/table/materialsQry','力学试验仿真模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(675,'仿真模型/更新几何属性壳单元','/platform/tests/mt/simuModel/table/shellUpd','力学试验仿真模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(676,'模型/试验网格/动画数据','/platform/tests/mt/testMesh/animation','力学试验图形试验数据',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(677,'模型/试验网格/云图数据','/platform/tests/mt/testMesh/colormap','力学试验图形试验数据',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(678,'模型/试验网格/基础模型','/platform/tests/mt/testMesh/geometry','力学试验图形试验数据',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(679,'模型/试验网格/模态阶次下拉','/platform/tests/mt/testMesh/modelSelect','力学试验图形试验数据',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(680,'试验数据折线图','/platform/tests/mt/testModel/pointLinesData','力学试验图形试验数据',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(681,'试验模型/试验测点数据','/platform/tests/mt/testModel/table/modalPointQry','力学试验模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(682,'试验模型/模态测点更新接口','/platform/tests/mt/testModel/table/modalPointUpd','力学试验模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(683,'试验模型/模态信息列表接口','/platform/tests/mt/testModel/table/modalQry','力学试验模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(684,'试验模型/测点连接关系列表接口','/platform/tests/mt/testModel/table/pointConnectionsQry','力学试验模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(685,'试验模型/测点连接关系更新接口','/platform/tests/mt/testModel/table/pointConnectionsUpd','力学试验模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(686,'试验模型/批量新增或更新静力试验测点','/platform/tests/mt/testModel/table/staticPointBatchUpd','力学试验模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(687,'试验模型/删除静力试验测点','/platform/tests/mt/testModel/table/staticPointDel','力学试验模型表格接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(688,'中台挡板文件下载信息','/platform/tests/mt/zt/api/gateway/file/publish/trial_file_publish','Zt接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(689,'中台挡板文件列表','/platform/tests/mt/zt/api/gateway/trial_file','Zt接口',NULL,NULL,'2026-07-08 19:50:55',NULL,NULL,NULL,NULL),(693,'查看作动筒数据详情','/business/actuator-data/get','作动筒数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(694,'查看作动筒数据','/business/actuator-data/latest','作动筒数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(695,'查看作动筒分页数据','/business/actuator-data/page','作动筒数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(696,'保存执行器','/business/actuator/create','作动筒',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(697,'删除执行器','/business/actuator/delete','作动筒',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(698,'批量删除执行器','/business/actuator/delete-list','作动筒',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(699,'查看执行器详情','/business/actuator/get','作动筒',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(701,'分页查看执行器列表','/business/actuator/page','作动筒',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(702,'修改执行器','/business/actuator/update','作动筒',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(703,'查看测点声发射数据详情','/business/ae-data/get','测点声发射数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(704,'查看测点声发射列表','/business/ae-data/latest','测点声发射数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(705,'查看测点声发射数据(通过批次号)','/business/ae-data/list-by-batch','测点声发射数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(706,'查看测点声发射数据分页列表','/business/ae-data/page','测点声发射数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(707,'查询 DIC 最近一批位移数据','/business/dic-data/latest-displacement','DIC数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(708,'查询 DIC 最近一批应变数据','/business/dic-data/latest-strain','DIC数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(709,'查看测点位移数据详情','/business/displacement-data/get','测点位移数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(710,'查看测点位移数据列表','/business/displacement-data/latest','测点位移数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(711,'查看测点位移数据列表(批次号)','/business/displacement-data/list-by-batch','测点位移数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(712,'查看测点位移数据分页列表','/business/displacement-data/page','测点位移数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(713,'查看测点光纤数据详情','/business/fiber-data/get','测点光纤数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(714,'查看测点光纤数据列表','/business/fiber-data/latest','测点光纤数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(715,'查看测点光纤数据(通过批次号)','/business/fiber-data/list-by-batch','测点光纤数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(716,'查看测点光纤数据分页列表','/business/fiber-data/page','测点光纤数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(717,'查看液位传感器数据数据详情','/business/liquid-data/get','液位传感器数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(718,'查看液位传感器数据列表','/business/liquid-data/latest','液位传感器数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(719,'查看液位传感器数据分页列表','/business/liquid-data/page','液位传感器数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(720,'新增模型参数','/business/model-param/create','模型参数',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(721,'获取当前正在使用的模型','/business/model-param/current','模型参数',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(722,'删除模型参数','/business/model-param/delete','模型参数',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(723,'批量删除模型参数','/business/model-param/delete-list','模型参数',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(724,'查询模型参数详细','/business/model-param/get','模型参数',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(725,'获得模型参数列表','/business/model-param/list','模型参数',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(726,'获得模型参数分页','/business/model-param/page','模型参数',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(727,'设置轴向0点','/business/model-param/set-axial-zero-point','模型参数',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(728,'设为当前使用的模型','/business/model-param/set-current','模型参数',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(729,'修改模型参数','/business/model-param/update','模型参数',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(730,'查询某模型已关联的测点编号列表','/business/model/point/list-by-model','模型测点关联',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(731,'查询某模型已关联的测点详情列表','/business/model/point/list-points','模型测点关联',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(732,'保存模型与测点关联（全量同步：移除未选中的旧关联，新增新关联）','/business/model/point/save','模型测点关联',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(733,'测点信息列表','/business/point/list','测点信息',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(734,'测点信息列表（通过模型id查询）','/business/point/list-by-model','测点信息',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(735,'测点信息列表(模型id、传感器类型名称查询)','/business/point/list-by-model-sensor','测点信息',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(736,'查看测点温度数据详情','/business/temperature-data/get','测点温度数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(737,'查看液位传感器数据列表','/business/temperature-data/latest','测点温度数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(738,'查看测点温度数据列表（通过批次号）','/business/temperature-data/list-by-batch','测点温度数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(739,'查看测点温度数据分页列表','/business/temperature-data/page','测点温度数据',NULL,NULL,'2026-08-10 09:47:23',NULL,NULL,NULL,NULL),(740,'查看执行器列表','/business/actuator/list','作动筒',NULL,NULL,'2026-08-10 10:06:40',NULL,NULL,NULL,NULL),(741,'查询作动筒数据详情','/admin-api/business/actuator-data/get','三维可视化 - 作动筒数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(742,'查询最新作动筒数据','/admin-api/business/actuator-data/latest','三维可视化 - 作动筒数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(743,'作动筒数据分页','/admin-api/business/actuator-data/page','三维可视化 - 作动筒数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(744,'新增作动筒','/admin-api/business/actuator/create','三维可视化 - 作动筒配置',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(745,'删除作动筒','/admin-api/business/actuator/delete','三维可视化 - 作动筒配置',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(746,'批量删除作动筒','/admin-api/business/actuator/delete-list','三维可视化 - 作动筒配置',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(747,'查询作动筒详情','/admin-api/business/actuator/get','三维可视化 - 作动筒配置',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(748,'作动筒列表','/admin-api/business/actuator/list','三维可视化 - 作动筒配置',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(749,'作动筒分页','/admin-api/business/actuator/page','三维可视化 - 作动筒配置',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(750,'修改作动筒','/admin-api/business/actuator/update','三维可视化 - 作动筒配置',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(751,'查询声发射数据详情','/admin-api/business/ae-data/get','三维可视化 - 声发射数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(752,'查询最新声发射数据','/admin-api/business/ae-data/latest','三维可视化 - 声发射数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(753,'按批次号查询声发射数据','/admin-api/business/ae-data/list-by-batch','三维可视化 - 声发射数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(754,'声发射数据分页','/admin-api/business/ae-data/page','三维可视化 - 声发射数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(755,'查询最新 DIC 位移数据','/admin-api/business/dic-data/latest-displacement','三维可视化 - DIC 数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(756,'查询最新 DIC 应变数据','/admin-api/business/dic-data/latest-strain','三维可视化 - DIC 数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(757,'查询位移数据详情','/admin-api/business/displacement-data/get','三维可视化 - 位移数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(758,'查询最新位移数据','/admin-api/business/displacement-data/latest','三维可视化 - 位移数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(759,'按批次号查询位移数据','/admin-api/business/displacement-data/list-by-batch','三维可视化 - 位移数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(760,'位移数据分页','/admin-api/business/displacement-data/page','三维可视化 - 位移数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(761,'查询光纤数据详情','/admin-api/business/fiber-data/get','三维可视化 - 光纤数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(762,'查询最新光纤数据','/admin-api/business/fiber-data/latest','三维可视化 - 光纤数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(763,'按批次号查询光纤数据','/admin-api/business/fiber-data/list-by-batch','三维可视化 - 光纤数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(764,'光纤数据分页','/admin-api/business/fiber-data/page','三维可视化 - 光纤数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(765,'查询液位数据详情','/admin-api/business/liquid-data/get','三维可视化 - 液位数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(766,'查询最新液位数据','/admin-api/business/liquid-data/latest','三维可视化 - 液位数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(767,'液位数据分页','/admin-api/business/liquid-data/page','三维可视化 - 液位数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(768,'新增模型参数','/admin-api/business/model-param/create','三维可视化 - 模型参数',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(769,'查询工况绑定的模型','/admin-api/business/model-param/current','三维可视化 - 模型参数',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(770,'删除模型参数','/admin-api/business/model-param/delete','三维可视化 - 模型参数',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(771,'批量删除模型参数','/admin-api/business/model-param/delete-list','三维可视化 - 模型参数',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(772,'查询模型参数详情','/admin-api/business/model-param/get','三维可视化 - 模型参数',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(773,'模型参数列表','/admin-api/business/model-param/list','三维可视化 - 模型参数',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(774,'模型参数分页','/admin-api/business/model-param/page','三维可视化 - 模型参数',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(775,'设置轴向0点','/admin-api/business/model-param/set-axial-zero-point','三维可视化 - 模型参数',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(776,'绑定工况使用的模型','/admin-api/business/model-param/set-current','三维可视化 - 模型参数',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(777,'修改模型参数','/admin-api/business/model-param/update','三维可视化 - 模型参数',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(778,'查询模型已关联测点编号','/admin-api/business/model/point/list-by-model','三维可视化 - 模型测点关联',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(779,'查询模型已关联测点详情','/admin-api/business/model/point/list-points','三维可视化 - 模型测点关联',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(780,'保存模型与测点关联','/admin-api/business/model/point/save','三维可视化 - 模型测点关联',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(781,'测点条件查询','/admin-api/business/point/list','三维可视化 - 测点信息',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(782,'测点信息列表（通过模型id查询）','/admin-api/business/point/list-by-model','测点信息',NULL,NULL,'2026-08-10 10:43:33',NULL,NULL,NULL,NULL),(783,'测点信息列表(模型id、传感器类型名称查询)','/admin-api/business/point/list-by-model-sensor','测点信息',NULL,NULL,'2026-08-10 10:43:33',NULL,NULL,NULL,NULL),(784,'查询温度数据详情','/admin-api/business/temperature-data/get','三维可视化 - 温度数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(785,'查询最新温度数据','/admin-api/business/temperature-data/latest','三维可视化 - 温度数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(786,'按批次号查询温度数据','/admin-api/business/temperature-data/list-by-batch','三维可视化 - 温度数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(787,'温度数据分页','/admin-api/business/temperature-data/page','三维可视化 - 温度数据',NULL,NULL,'2026-08-31 13:54:12',NULL,NULL,NULL,NULL),(835,'按试验查询绑定的模型','/admin-api/business/model-param/current-by-test-measure','三维可视化 - 模型参数',NULL,NULL,'2026-08-17 17:15:53',NULL,NULL,NULL,NULL),(836,'按试验查询测点','/admin-api/business/point/list-by-test-measure','三维可视化 - 测点信息',NULL,NULL,'2026-08-17 17:15:53',NULL,NULL,NULL,NULL),(837,'按工况查询测点','/admin-api/business/point/list-by-work-condition','三维可视化 - 测点信息',NULL,NULL,'2026-08-17 17:15:53',NULL,NULL,NULL,NULL),(838,'上传文件至华天系统','/platform/tests/thirdSystem/crownModelUploadFile','三方系统API接口',NULL,NULL,'2026-08-31 16:08:10',NULL,NULL,NULL,NULL),(839,'同步试验测点信息','/platform/tests/testWorkCondition/syncTestPoint','试验工况信息接口',NULL,NULL,'2026-09-04 10:50:12',NULL,NULL,NULL,NULL),(840,'获取华天最新任务ID','/platform/tests/thirdSystem/crownGetTaskInfo','三方系统API接口',NULL,NULL,'2026-10-21 10:10:44',NULL,NULL,NULL,NULL),(841,'上传历史试验数据文件','/platform/tests/testMeasurement/uploadHisTestDataFile','试验测量信息接口',NULL,NULL,'2026-10-22 10:34:41',NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `t_sys_permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_sys_role`
--

DROP TABLE IF EXISTS `t_sys_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_sys_role` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '系统角色信息自增主键',
  `role_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '角色名称',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  `role_type` int DEFAULT NULL COMMENT '角色类型：0-普通用户，1-系统管理员，2-安全保密员，3-安全审计员',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `t_sys_role_role_name` (`role_name`) USING BTREE COMMENT '系统角色名称唯一限制'
) ENGINE=InnoDB AUTO_INCREMENT=46 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='系统角色信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_sys_role`
--

LOCK TABLES `t_sys_role` WRITE;
/*!40000 ALTER TABLE `t_sys_role` DISABLE KEYS */;
INSERT INTO `t_sys_role` VALUES (1,'common',NULL,NULL,'2026-07-21 18:59:32',NULL,4,0),(2,'admin',NULL,NULL,'2026-07-22 16:13:46',NULL,NULL,1),(3,'security',NULL,NULL,'2026-07-22 16:23:05',NULL,NULL,2);
/*!40000 ALTER TABLE `t_sys_role` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_sys_role_permission`
--

DROP TABLE IF EXISTS `t_sys_role_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_sys_role_permission` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '系统角色权限信息自增主键',
  `role_id` bigint unsigned NOT NULL COMMENT '角色ID',
  `permission_id` bigint unsigned NOT NULL COMMENT '权限名 ID',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `t_sys_role_permission_role_id` (`role_id`) USING BTREE COMMENT '角色 ID 索引'
) ENGINE=InnoDB AUTO_INCREMENT=9178 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='系统角色权限信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_sys_role_permission`
--

LOCK TABLES `t_sys_role_permission` WRITE;
/*!40000 ALTER TABLE `t_sys_role_permission` DISABLE KEYS */;
INSERT INTO `t_sys_role_permission` VALUES (8838,1,512,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8839,1,513,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8840,1,514,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8841,1,515,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8842,1,516,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8843,1,517,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8844,1,518,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8845,1,519,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8846,1,520,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8847,1,521,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8848,1,522,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8849,1,523,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8850,1,524,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8851,1,525,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8852,1,526,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8853,1,527,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8854,1,528,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8855,1,529,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8856,1,530,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8857,1,531,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8858,1,532,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8859,1,533,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8860,1,534,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8861,1,535,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8862,1,536,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8863,1,537,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8864,1,538,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8865,1,539,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8866,1,540,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8867,1,541,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8868,1,542,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8869,1,543,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8870,1,544,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8871,1,545,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8872,1,546,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8873,1,547,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8874,1,548,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8875,1,549,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8876,1,550,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8877,1,551,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8878,1,552,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8879,1,553,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8880,1,554,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8881,1,555,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8882,1,556,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8883,1,557,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8884,1,558,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8885,1,559,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8886,1,560,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8887,1,561,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8888,1,562,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8889,1,563,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8890,1,564,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8891,1,565,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8892,1,566,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8893,1,567,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8894,1,568,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8895,1,569,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8896,1,570,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8897,1,571,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8898,1,572,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8899,1,573,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8900,1,574,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8901,1,575,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8902,1,576,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8903,1,577,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8904,1,578,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8905,1,579,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8906,1,580,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8907,1,581,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8908,1,582,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8909,1,583,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8910,1,584,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8911,1,585,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8912,1,586,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8913,1,587,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8914,1,588,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8915,1,589,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8916,1,590,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8917,1,591,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8918,1,592,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8919,1,593,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8920,1,594,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8921,1,595,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8922,1,596,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8923,1,597,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8924,1,598,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8925,1,599,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8926,1,600,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8927,1,601,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8928,1,602,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8929,1,603,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8930,1,604,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8931,1,605,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8932,1,606,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8933,1,607,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8934,1,608,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8935,1,609,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8936,1,610,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8937,1,611,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8938,1,612,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8939,1,613,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8940,1,614,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8941,1,615,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8942,1,616,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8943,1,617,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8944,1,618,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8945,1,619,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8946,1,620,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8947,1,621,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8948,1,622,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8949,1,623,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8950,1,624,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8951,1,625,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8952,1,626,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8953,1,627,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8954,1,628,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8955,1,629,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8956,1,630,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8957,1,631,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8958,1,632,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8959,1,633,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8960,1,634,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8961,1,635,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8962,1,636,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8963,1,637,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8964,1,638,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8965,1,639,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8966,1,640,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8967,1,641,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8968,1,642,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8969,1,643,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8970,1,644,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8971,1,645,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8972,1,646,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8973,1,647,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8974,1,648,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8975,1,649,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8976,1,650,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8977,1,651,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8978,1,652,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8979,1,653,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8980,1,654,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8981,1,655,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8982,1,656,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8983,1,657,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8984,1,658,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8985,1,659,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8986,1,660,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8987,1,661,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8988,1,662,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8989,1,663,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8990,1,664,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8991,1,665,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8992,1,666,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8993,1,667,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8994,1,668,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8995,1,669,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8996,1,670,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8997,1,671,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8998,1,672,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(8999,1,673,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9000,1,674,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9001,1,675,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9002,1,676,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9003,1,677,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9004,1,678,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9005,1,679,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9006,1,680,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9007,1,681,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9008,1,682,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9009,1,683,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9010,1,684,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9011,1,685,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9012,1,686,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9013,1,687,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9014,1,688,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9015,1,689,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9016,1,693,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9017,1,694,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9018,1,695,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9019,1,696,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9020,1,697,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9021,1,698,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9022,1,699,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9023,1,700,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9024,1,701,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9025,1,702,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9026,1,703,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9027,1,704,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9028,1,705,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9029,1,706,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9030,1,707,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9031,1,708,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9032,1,709,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9033,1,710,NULL,'2026-08-31 19:26:10','2026-08-31 19:26:10'),(9034,1,711,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9035,1,712,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9036,1,713,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9037,1,714,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9038,1,715,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9039,1,716,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9040,1,717,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9041,1,718,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9042,1,719,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9043,1,720,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9044,1,721,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9045,1,722,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9046,1,723,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9047,1,724,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9048,1,725,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9049,1,726,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9050,1,727,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9051,1,728,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9052,1,729,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9053,1,730,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9054,1,731,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9055,1,732,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9056,1,733,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9057,1,734,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9058,1,735,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9059,1,736,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9060,1,737,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9061,1,738,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9062,1,739,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9063,1,740,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9064,1,741,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9065,1,742,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9066,1,743,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9067,1,744,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9068,1,745,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9069,1,746,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9070,1,747,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9071,1,748,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9072,1,749,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9073,1,750,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9074,1,751,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9075,1,752,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9076,1,753,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9077,1,754,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9078,1,755,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9079,1,756,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9080,1,757,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9081,1,758,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9082,1,759,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9083,1,760,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9084,1,761,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9085,1,762,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9086,1,763,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9087,1,764,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9088,1,765,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9089,1,766,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9090,1,767,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9091,1,768,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9092,1,769,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9093,1,770,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9094,1,771,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9095,1,772,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9096,1,773,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9097,1,774,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9098,1,775,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9099,1,776,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9100,1,777,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9101,1,778,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9102,1,779,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9103,1,780,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9104,1,781,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9105,1,782,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9106,1,783,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9107,1,784,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9108,1,785,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9109,1,786,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9110,1,787,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9111,1,835,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9112,1,836,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9113,1,837,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9114,1,838,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9115,1,452,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9116,1,453,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9117,1,454,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9118,1,455,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9119,1,456,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9120,1,457,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9121,1,458,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9122,1,459,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9123,1,460,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9124,1,461,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9125,1,462,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9126,1,463,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9127,1,464,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9128,1,465,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9129,1,466,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9130,1,467,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9131,1,468,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9132,1,469,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9133,1,470,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9134,1,471,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9135,1,472,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9136,1,473,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9137,1,474,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9138,1,475,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9139,1,476,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9140,1,477,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9141,1,478,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9142,1,479,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9143,1,480,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9144,1,481,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9145,1,482,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9146,1,483,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9147,1,484,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9148,1,485,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9149,1,486,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9150,1,487,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9151,1,488,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9152,1,489,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9153,1,490,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9154,1,491,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9155,1,492,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9156,1,493,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9157,1,494,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9158,1,495,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9159,1,496,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9160,1,497,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9161,1,498,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9162,1,499,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9163,1,500,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9164,1,501,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9165,1,502,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9166,1,503,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9167,1,504,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9168,1,505,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9169,1,506,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9170,1,507,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9171,1,508,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9172,1,509,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9173,1,510,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9174,1,511,NULL,'2026-08-31 19:26:11','2026-08-31 19:26:11'),(9175,1,839,NULL,NULL,'2026-09-04 10:54:33'),(9176,1,840,NULL,NULL,'2026-10-21 15:41:40'),(9177,1,841,NULL,NULL,'2026-10-22 10:27:53');
/*!40000 ALTER TABLE `t_sys_role_permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_sys_user_role`
--

DROP TABLE IF EXISTS `t_sys_user_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_sys_user_role` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '系统用户角色信息自增主键',
  `user_id` bigint unsigned NOT NULL COMMENT '用户 ID',
  `role_id` bigint unsigned NOT NULL COMMENT '角色 ID',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `t_sys_user_role_user_id` (`user_id`) USING BTREE COMMENT '用户 ID 索引',
  KEY `t_sys_user_role_role_id` (`role_id`) USING BTREE COMMENT '角色 ID 索引'
) ENGINE=InnoDB AUTO_INCREMENT=54 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='系统用户角色信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_sys_user_role`
--

LOCK TABLES `t_sys_user_role` WRITE;
/*!40000 ALTER TABLE `t_sys_user_role` DISABLE KEYS */;
INSERT INTO `t_sys_user_role` VALUES (2,3,2,NULL,NULL,'2026-08-31 19:23:52'),(3,4,3,NULL,NULL,'2026-07-22 16:23:17'),(52,1,1,NULL,'2026-07-22 16:37:23','2026-07-22 16:37:23'),(53,2,1,NULL,'2026-08-31 19:23:13','2026-08-31 19:26:53');
/*!40000 ALTER TABLE `t_sys_user_role` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_test_code`
--

DROP TABLE IF EXISTS `t_test_code`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_test_code` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '试验代号维护信息表主键id',
  `test_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '试验代号',
  `test_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '试验名称',
  `test_major` smallint DEFAULT NULL COMMENT '试验专业',
  `test_type` smallint DEFAULT NULL COMMENT '试验类型：0-热，1-静，2-模态',
  `security_class` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '密级：0-公开，1-内部，2-秘密，3-机密，4-绝密',
  `user_id_scope` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '知悉范围个人id，JSON类型字段，JSONArray',
  `status` smallint DEFAULT NULL COMMENT '试验状态：1-已完成，0-未完成',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `crown_project_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '华天工程ID',
  `crown_document_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '华天文档ID',
  PRIMARY KEY (`id`) USING BTREE COMMENT '试验代号维护信息表主键索引'
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='试验代号维护信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_test_code`
--

LOCK TABLES `t_test_code` WRITE;
/*!40000 ALTER TABLE `t_test_code` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_test_code` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_test_data_unit`
--

DROP TABLE IF EXISTS `t_test_data_unit`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_test_data_unit` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT 'imc试验数据单位ID，自增主键',
  `unit` smallint NOT NULL COMMENT '协议中返回的数据单位',
  `unit_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '单位代码',
  `sense` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '评估指标',
  `test_type` smallint DEFAULT '0' COMMENT '试验类型：0-热试验，1-静力',
  `sensor_type_id` bigint DEFAULT NULL COMMENT '传感器类型id',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT 'imc试验数据单位表主键'
) ENGINE=InnoDB AUTO_INCREMENT=980 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='imc试验数据单位信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_test_data_unit`
--

LOCK TABLES `t_test_data_unit` WRITE;
/*!40000 ALTER TABLE `t_test_data_unit` DISABLE KEYS */;
INSERT INTO `t_test_data_unit` VALUES (1,2,'℃','温度',0,29,NULL,NULL,'2026-09-08 14:15:07',NULL,NULL),(4,3,'μeps','应变',0,23,NULL,NULL,'2026-09-08 14:15:16',NULL,NULL),(5,4,'mm','位移',0,21,NULL,NULL,'2026-09-08 14:12:56',NULL,NULL);
/*!40000 ALTER TABLE `t_test_data_unit` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_test_file`
--

DROP TABLE IF EXISTS `t_test_file`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_test_file` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '试验文件信息 ID，自增主键',
  `test_file_url` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '试验文件url, 模态试验：unv文件',
  `file_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '文件名称',
  `work_condition_id` bigint unsigned DEFAULT NULL COMMENT '试验工况id',
  `measure_id` bigint DEFAULT NULL COMMENT '试验测量id',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '试验文件信息表主键'
) ENGINE=InnoDB AUTO_INCREMENT=119 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='试验文件信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_test_file`
--

LOCK TABLES `t_test_file` WRITE;
/*!40000 ALTER TABLE `t_test_file` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_test_file` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_test_major`
--

DROP TABLE IF EXISTS `t_test_major`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_test_major` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '试验专业信息主键id',
  `label` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '专业名称',
  `parent_label` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '父专业名称',
  `major_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '专业代号',
  `dept_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '部门代号',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '试验专业信息表主键索引'
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='试验专业信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_test_major`
--

LOCK TABLES `t_test_major` WRITE;
/*!40000 ALTER TABLE `t_test_major` DISABLE KEYS */;
INSERT INTO `t_test_major` VALUES (1,'结构振动+静力试验','静强度','JL','QD',NULL,NULL,'2026-09-03 13:59:51',NULL,NULL),(2,'结构静强度试验','静强度','JQ','QD',NULL,NULL,'2026-09-03 15:39:34',NULL,NULL),(3,'结构常温疲劳试验','静强度','PL','QD',NULL,NULL,'2026-09-03 15:39:36',NULL,NULL),(4,'结构稳定性试验','静强度','WD','QD',NULL,NULL,'2026-09-03 15:40:07',NULL,NULL),(5,'结构静刚度试验','静强度','JD','QD',NULL,NULL,'2026-09-03 15:40:40',NULL,NULL),(6,'力热联合试验','热强度','LH','QD',NULL,NULL,'2026-09-03 14:02:05',NULL,NULL),(7,'防隔热试验','热强度','GR','QD',NULL,NULL,'2026-09-03 15:41:15',NULL,NULL),(8,'模态试验','动力学','MT','DL',NULL,NULL,'2026-09-03 15:46:19',NULL,NULL),(9,'载荷与力学环境测试','动力学','ZL','DL',NULL,NULL,'2026-09-03 15:46:19',NULL,NULL),(10,'伺服弹性试验','动力学','TX','DL',NULL,NULL,'2026-09-03 15:46:17',NULL,NULL),(11,'液体动力学试验','动力学','YD','DL',NULL,NULL,'2026-09-03 15:46:16',NULL,NULL),(12,'分离试验','动力学','FL','DL',NULL,NULL,'2026-09-03 15:46:15',NULL,NULL),(13,'自然环境试验','环境工程','ZR','HJ',NULL,NULL,'2026-09-03 15:46:12',NULL,NULL),(14,'力学环境试验','环境工程','LX','HJ',NULL,NULL,'2026-09-03 15:46:10',NULL,NULL),(15,'可靠性试验','可靠性','KK','KK',NULL,NULL,'2026-09-03 15:46:07',NULL,NULL),(16,'加速寿命试验','可靠性','SM','KK',NULL,NULL,'2026-09-03 15:46:04',NULL,NULL),(17,'复合环境试验','复合试验','FH','FH',NULL,NULL,'2026-09-03 15:46:00',NULL,NULL),(18,'多长耦合动力学试验','复合试验','OH','FH',NULL,NULL,'2026-09-03 15:45:59',NULL,NULL);
/*!40000 ALTER TABLE `t_test_major` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_test_measurement`
--

DROP TABLE IF EXISTS `t_test_measurement`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_test_measurement` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '试验测量信息 ID，自增主键',
  `work_condition_id` bigint unsigned NOT NULL COMMENT '试验工况id',
  `start_time` datetime DEFAULT NULL COMMENT '开始时间',
  `end_time` datetime DEFAULT NULL COMMENT '结束时间',
  `simulation_file_id` bigint DEFAULT NULL COMMENT '仿真文件id',
  `duration` int DEFAULT '0' COMMENT '持续时间（秒）',
  `status` smallint DEFAULT '2' COMMENT '测量状态 2 未开始 0-进行中 1-已完成',
  `test_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '试验代号',
  `type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '预试 正式',
  `times` int DEFAULT NULL COMMENT '次数',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '标题',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  `version` int DEFAULT NULL COMMENT '版本号',
  PRIMARY KEY (`id`) USING BTREE COMMENT '试验测量信息表主键'
) ENGINE=InnoDB AUTO_INCREMENT=827 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='试验测量信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_test_measurement`
--

LOCK TABLES `t_test_measurement` WRITE;
/*!40000 ALTER TABLE `t_test_measurement` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_test_measurement` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_test_mode`
--

DROP TABLE IF EXISTS `t_test_mode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_test_mode` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '模态试验信息ID，自增主键',
  `mode_id` int DEFAULT NULL COMMENT '模态阶数',
  `frequency` double DEFAULT NULL COMMENT '模态频率',
  `point` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '测点编号',
  `coordinate_direction` int DEFAULT NULL COMMENT '坐标方向：1:x,2:y,3:z,-1:-x,-2:-y,-3:-z',
  `data` double DEFAULT NULL COMMENT '值',
  `measure_id` bigint DEFAULT NULL COMMENT '试验测量id',
  `origin_file_id` bigint DEFAULT NULL COMMENT '原始文件',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE,
  KEY `t_test_mode_origin_file_id_index` (`origin_file_id`) USING BTREE COMMENT '文件id索引'
) ENGINE=InnoDB AUTO_INCREMENT=272754 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='模态试验信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_test_mode`
--

LOCK TABLES `t_test_mode` WRITE;
/*!40000 ALTER TABLE `t_test_mode` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_test_mode` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_test_origin_data`
--

DROP TABLE IF EXISTS `t_test_origin_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_test_origin_data` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '原始数据信息 ID，自增主键',
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '原始数据',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '原始数据信息表主键'
) ENGINE=InnoDB AUTO_INCREMENT=111010 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='原始数据信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_test_origin_data`
--

LOCK TABLES `t_test_origin_data` WRITE;
/*!40000 ALTER TABLE `t_test_origin_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_test_origin_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_test_origin_data_test`
--

DROP TABLE IF EXISTS `t_test_origin_data_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_test_origin_data_test` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '历测试史原始数据信息 ID，自增主键',
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '原始数据',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '测试原始数据信息表主键'
) ENGINE=InnoDB AUTO_INCREMENT=160 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='测试数据信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_test_origin_data_test`
--

LOCK TABLES `t_test_origin_data_test` WRITE;
/*!40000 ALTER TABLE `t_test_origin_data_test` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_test_origin_data_test` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_test_work_condition`
--

DROP TABLE IF EXISTS `t_test_work_condition`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_test_work_condition` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '试验工况信息 ID，自增主键',
  `condition_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '试验工况名称',
  `condition_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '试验工况类型',
  `test_article_id` bigint unsigned DEFAULT NULL COMMENT '试验件id',
  `test_id` bigint NOT NULL COMMENT '试验id',
  `scene_id` bigint DEFAULT NULL COMMENT '场景id',
  `simulation_file_id` bigint DEFAULT NULL COMMENT '仿真文件id',
  `station_id` bigint DEFAULT NULL COMMENT '工位id',
  `level_file_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `file_content` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '文件内容',
  `start_time` datetime DEFAULT NULL COMMENT '申请开始时间',
  `end_time` datetime DEFAULT NULL COMMENT '申请结束时间',
  `test_article_product_id` bigint DEFAULT NULL COMMENT '装配后试验产品id',
  `operate_user` bigint DEFAULT NULL COMMENT '开始结束的人',
  `status` smallint unsigned DEFAULT '0' COMMENT '试验状态：1-已完成，0-未完成',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  `level_file_security_class` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '密级：0-内部，1-公开，2-秘密，3-机密，4绝密',
  `crown_one_project_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '华天一级工程ID',
  `crown_two_project_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '华天二级工程ID',
  `crown_one_document_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '华天一级文档ID',
  PRIMARY KEY (`id`) USING BTREE COMMENT '试验信息表主键',
  KEY `t_test_work_condition_test_article` (`test_article_id`) USING BTREE COMMENT '试验件id索引'
) ENGINE=InnoDB AUTO_INCREMENT=410 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='试验工况信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_test_work_condition`
--

LOCK TABLES `t_test_work_condition` WRITE;
/*!40000 ALTER TABLE `t_test_work_condition` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_test_work_condition` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_test_work_condition_tree`
--

DROP TABLE IF EXISTS `t_test_work_condition_tree`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_test_work_condition_tree` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '工况二维图信息表主键id',
  `work_condition_id` bigint unsigned NOT NULL COMMENT '试验工况id',
  `test_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '试验名称',
  `tree` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '树结构',
  `image_file` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '工况二维图信息表主键索引'
) ENGINE=InnoDB AUTO_INCREMENT=79 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='工况二维图信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_test_work_condition_tree`
--

LOCK TABLES `t_test_work_condition_tree` WRITE;
/*!40000 ALTER TABLE `t_test_work_condition_tree` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_test_work_condition_tree` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_three_control`
--

DROP TABLE IF EXISTS `t_three_control`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_three_control` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '三维控制信息 ID，自增主键',
  `port1` int NOT NULL COMMENT '端口号',
  `port2` int NOT NULL COMMENT '端口号',
  `port3` int NOT NULL COMMENT '端口号',
  `user_id` bigint NOT NULL COMMENT '登录的用户id',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '三维控制信息表主键'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='三维控制信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_three_control`
--

LOCK TABLES `t_three_control` WRITE;
/*!40000 ALTER TABLE `t_three_control` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_three_control` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_user`
--

DROP TABLE IF EXISTS `t_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_user` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '人员信息 ID，自增主键',
  `login_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '登录名（英文）',
  `user_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '人员名称（中文）',
  `user_key_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'key用户名',
  `user_department_id` bigint unsigned DEFAULT NULL COMMENT '人员部门id',
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '密码',
  `last_login_ip` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '最后登录 IP 地址',
  `last_login_time` datetime DEFAULT NULL COMMENT '最后登录时间',
  `is_enable` tinyint unsigned NOT NULL DEFAULT '1' COMMENT '是否启用：0-否/1-是',
  `security_class` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '密级：0-内部，1-一般，2-重要，3核心',
  `user_type` tinyint DEFAULT '0' COMMENT '用户类型：0-普通用户，1-系统管理员，2-安全保密员，3-安全审计员',
  `system_id` bigint DEFAULT NULL COMMENT '中台用户id',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '人员信息表主键',
  UNIQUE KEY `t_user_pk` (`user_name`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='人员信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_user`
--

LOCK TABLES `t_user` WRITE;
/*!40000 ALTER TABLE `t_user` DISABLE KEYS */;
INSERT INTO `t_user` VALUES (1,'dev','dev','dev',1,NULL,NULL,NULL,1,'087F247EB607924FD57EA35E88CF0A77',0,0,NULL,'2026-01-26 11:08:36','2026-07-22 16:44:15',1,4),(2,'test','test','test',1,NULL,NULL,NULL,1,'087f247eb607924fd57ea35e88cf0a77',0,0,NULL,'2026-01-26 11:08:36','2026-08-31 20:17:16',1,2),(3,'admin','admin','admin',1,NULL,NULL,NULL,1,'087F247EB607924FD57EA35E88CF0A77',0,0,NULL,'2026-01-26 11:08:36','2026-07-22 16:45:11',1,NULL),(4,'security','security','security',1,NULL,NULL,NULL,1,'087F247EB607924FD57EA35E88CF0A77',0,0,NULL,NULL,'2026-07-22 16:45:13',1,NULL);
/*!40000 ALTER TABLE `t_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_user_login_history`
--

DROP TABLE IF EXISTS `t_user_login_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_user_login_history` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户登录信息主键id',
  `user_id` bigint DEFAULT NULL COMMENT '用户id',
  `login_ip` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '登录ip',
  `login_time` datetime DEFAULT NULL COMMENT '登录时间',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_user_login_history`
--

LOCK TABLES `t_user_login_history` WRITE;
/*!40000 ALTER TABLE `t_user_login_history` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_user_login_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_user_msg`
--

DROP TABLE IF EXISTS `t_user_msg`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_user_msg` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '审核用户表消息 id',
  `msg_param` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '消息参数内容',
  `msg_operate` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '消息操作类型：修改/删除/新增/解锁/冻结',
  `operate_object` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '操作对象：user/role',
  `msg_status` int DEFAULT NULL COMMENT '消息状态：0-待审核/1-通过/2-驳回',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_user_msg`
--

LOCK TABLES `t_user_msg` WRITE;
/*!40000 ALTER TABLE `t_user_msg` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_user_msg` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_user_point_select`
--

DROP TABLE IF EXISTS `t_user_point_select`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_user_point_select` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '用户选中的测点信息 ID，自增主键',
  `user_id` bigint unsigned DEFAULT NULL COMMENT '用户ID',
  `test_id` bigint unsigned DEFAULT NULL COMMENT '测量ID',
  `point_id` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '测点ID，JSONArray',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '解释说明',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  PRIMARY KEY (`id`) USING BTREE COMMENT '用户选中的测点信息表主键'
) ENGINE=InnoDB AUTO_INCREMENT=330 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='用户选中的测点信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_user_point_select`
--

LOCK TABLES `t_user_point_select` WRITE;
/*!40000 ALTER TABLE `t_user_point_select` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_user_point_select` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_user_template`
--

DROP TABLE IF EXISTS `t_user_template`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_user_template` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '用户模板信息 ID，自增主键',
  `template_file` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '模板',
  `test_type` smallint DEFAULT NULL COMMENT '试验类型：0-热，1-静，2-模态',
  `create_by` bigint DEFAULT NULL COMMENT '创建人',
  `update_by` bigint DEFAULT NULL COMMENT '修改人',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=DYNAMIC COMMENT='用户模板信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_user_template`
--

LOCK TABLES `t_user_template` WRITE;
/*!40000 ALTER TABLE `t_user_template` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_user_template` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_warn_rule`
--

DROP TABLE IF EXISTS `t_warn_rule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_warn_rule` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '预警规则 ID，自增主键',
  `warn_rule_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '监视规则名称',
  `unit_id` bigint unsigned NOT NULL COMMENT '规则类型id',
  `threshold_value` double(20,0) unsigned DEFAULT NULL COMMENT '阈值 1000',
  `rule_code` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '规则语句',
  `is_enable` tinyint unsigned NOT NULL COMMENT '是否启用：1-启用，0-禁用',
  `operator` varchar(5) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '运算符',
  `test_type` smallint DEFAULT NULL COMMENT '试验类型：0-热试验文件',
  `create_user_id` bigint DEFAULT NULL COMMENT '创建人id',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '预警规则信息表主键'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='预警规则模板信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_warn_rule`
--

LOCK TABLES `t_warn_rule` WRITE;
/*!40000 ALTER TABLE `t_warn_rule` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_warn_rule` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_warn_rule_point`
--

DROP TABLE IF EXISTS `t_warn_rule_point`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_warn_rule_point` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '测点预警规则 ID，自增主键',
  `warn_rule_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '监视规则名称',
  `unit_id` bigint unsigned NOT NULL COMMENT '规则类型id',
  `threshold_value` double(20,0) unsigned DEFAULT NULL COMMENT '阈值 1000',
  `rule_code` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin COMMENT '规则语句',
  `is_enable` tinyint unsigned NOT NULL COMMENT '是否启用：1-启用，0-禁用',
  `operator` varchar(5) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '运算符',
  `test_type` smallint DEFAULT NULL COMMENT '试验类型：0-热试验文件',
  `test_id` bigint DEFAULT NULL COMMENT '试验id',
  `point_id` bigint DEFAULT NULL COMMENT '测点id',
  `create_user_id` bigint DEFAULT NULL COMMENT '创建人id',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '备注信息',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE COMMENT '测点预警规则信息表主键'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin ROW_FORMAT=DYNAMIC COMMENT='测点预警规则信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_warn_rule_point`
--

LOCK TABLES `t_warn_rule_point` WRITE;
/*!40000 ALTER TABLE `t_warn_rule_point` DISABLE KEYS */;
/*!40000 ALTER TABLE `t_warn_rule_point` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-09 22:59:46
-- Tables not created by db.py. Includes schema and current data.
-- Import replaces existing selected tables.
CREATE DATABASE IF NOT EXISTS `db_simu_real_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `db_simu_real_test`;

