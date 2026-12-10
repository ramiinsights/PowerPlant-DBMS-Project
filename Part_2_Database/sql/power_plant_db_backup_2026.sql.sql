CREATE DATABASE  IF NOT EXISTS `power_plant_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `power_plant_db`;
-- MySQL dump 10.13  Distrib 8.0.43, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: power_plant_db
-- ------------------------------------------------------
-- Server version	8.0.43

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `area`
--

DROP TABLE IF EXISTS `area`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `area` (
  `area_id` varchar(10) NOT NULL,
  `area_name` varchar(100) NOT NULL,
  `feeder_id` varchar(10) NOT NULL,
  PRIMARY KEY (`area_id`),
  KEY `feeder_id` (`feeder_id`),
  CONSTRAINT `area_ibfk_1` FOREIGN KEY (`feeder_id`) REFERENCES `distribution_feeder` (`feeder_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `area`
--

LOCK TABLES `area` WRITE;
/*!40000 ALTER TABLE `area` DISABLE KEYS */;
INSERT INTO `area` VALUES ('A001','Mirpur','FD001'),('A002','Uttara','FD002');
/*!40000 ALTER TABLE `area` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `demand_record`
--

DROP TABLE IF EXISTS `demand_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `demand_record` (
  `demand_id` varchar(10) NOT NULL,
  `area_id` varchar(10) DEFAULT NULL,
  `demand_mw` int NOT NULL,
  `demand_date` date NOT NULL,
  PRIMARY KEY (`demand_id`),
  KEY `area_id` (`area_id`),
  CONSTRAINT `demand_record_ibfk_1` FOREIGN KEY (`area_id`) REFERENCES `area` (`area_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `demand_record`
--

LOCK TABLES `demand_record` WRITE;
/*!40000 ALTER TABLE `demand_record` DISABLE KEYS */;
INSERT INTO `demand_record` VALUES ('D001','A001',150,'2026-10-09'),('D002','A002',120,'2026-10-09');
/*!40000 ALTER TABLE `demand_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `distribution_feeder`
--

DROP TABLE IF EXISTS `distribution_feeder`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `distribution_feeder` (
  `feeder_id` varchar(10) NOT NULL,
  `feeder_name` varchar(100) NOT NULL,
  `substation_id` varchar(10) NOT NULL,
  `area` varchar(100) NOT NULL,
  `voltage_kv` int NOT NULL,
  `status` varchar(20) NOT NULL,
  PRIMARY KEY (`feeder_id`),
  KEY `substation_id` (`substation_id`),
  CONSTRAINT `distribution_feeder_ibfk_1` FOREIGN KEY (`substation_id`) REFERENCES `substation` (`substation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `distribution_feeder`
--

LOCK TABLES `distribution_feeder` WRITE;
/*!40000 ALTER TABLE `distribution_feeder` DISABLE KEYS */;
INSERT INTO `distribution_feeder` VALUES ('FD001','Mirpur Feeder','DS001','Mirpur',33,'Active'),('FD002','Uttara Feeder','DS001','Uttara',33,'Active');
/*!40000 ALTER TABLE `distribution_feeder` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `generating_unit`
--

DROP TABLE IF EXISTS `generating_unit`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `generating_unit` (
  `unit_id` varchar(10) NOT NULL,
  `plant_id` varchar(10) NOT NULL,
  `unit_name` varchar(100) NOT NULL,
  `capacity_mw` int NOT NULL,
  `status` varchar(20) NOT NULL,
  PRIMARY KEY (`unit_id`),
  KEY `plant_id` (`plant_id`),
  CONSTRAINT `generating_unit_ibfk_1` FOREIGN KEY (`plant_id`) REFERENCES `power_plant` (`plant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `generating_unit`
--

LOCK TABLES `generating_unit` WRITE;
/*!40000 ALTER TABLE `generating_unit` DISABLE KEYS */;
INSERT INTO `generating_unit` VALUES ('U001','PP001','Generating Unit 1',250,'Running'),('U002','PP001','Generating Unit 2',250,'Running');
/*!40000 ALTER TABLE `generating_unit` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `generation_audit_log`
--

DROP TABLE IF EXISTS `generation_audit_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `generation_audit_log` (
  `log_id` int NOT NULL AUTO_INCREMENT,
  `generation_id` varchar(10) NOT NULL,
  `unit_id` varchar(10) NOT NULL,
  `generation_mw` int NOT NULL,
  `action_type` varchar(20) NOT NULL,
  `action_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `generation_audit_log`
--

LOCK TABLES `generation_audit_log` WRITE;
/*!40000 ALTER TABLE `generation_audit_log` DISABLE KEYS */;
INSERT INTO `generation_audit_log` VALUES (1,'G003','U001',200,'INSERT','2026-10-09 05:57:33');
/*!40000 ALTER TABLE `generation_audit_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `generation_record`
--

DROP TABLE IF EXISTS `generation_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `generation_record` (
  `generation_id` varchar(10) NOT NULL,
  `unit_id` varchar(10) NOT NULL,
  `generation_mw` int NOT NULL,
  `generation_date` date NOT NULL,
  PRIMARY KEY (`generation_id`),
  KEY `unit_id` (`unit_id`),
  CONSTRAINT `generation_record_ibfk_1` FOREIGN KEY (`unit_id`) REFERENCES `generating_unit` (`unit_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `generation_record`
--

LOCK TABLES `generation_record` WRITE;
/*!40000 ALTER TABLE `generation_record` DISABLE KEYS */;
INSERT INTO `generation_record` VALUES ('G001','U001',220,'2026-10-09'),('G002','U002',210,'2026-10-09'),('G003','U001',200,'2026-10-09');
/*!40000 ALTER TABLE `generation_record` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `after_generation_insert` AFTER INSERT ON `generation_record` FOR EACH ROW BEGIN
    INSERT INTO generation_audit_log (
        generation_id,
        unit_id,
        generation_mw,
        action_type
    )
    VALUES (
        NEW.generation_id,
        NEW.unit_id,
        NEW.generation_mw,
        'INSERT'
    );
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `maintenance`
--

DROP TABLE IF EXISTS `maintenance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `maintenance` (
  `maintenance_id` varchar(10) NOT NULL,
  `unit_id` varchar(10) DEFAULT NULL,
  `maintenance_type` varchar(50) DEFAULT NULL,
  `start_date` date NOT NULL,
  `end_date` date DEFAULT NULL,
  `status` varchar(20) NOT NULL,
  PRIMARY KEY (`maintenance_id`),
  KEY `unit_id` (`unit_id`),
  CONSTRAINT `maintenance_ibfk_1` FOREIGN KEY (`unit_id`) REFERENCES `generating_unit` (`unit_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `maintenance`
--

LOCK TABLES `maintenance` WRITE;
/*!40000 ALTER TABLE `maintenance` DISABLE KEYS */;
INSERT INTO `maintenance` VALUES ('M001','U001','Routine Maintenance','2026-10-01','2026-10-03','Completed'),('M002','U002','Inspection','2026-10-05','2026-10-06','Completed');
/*!40000 ALTER TABLE `maintenance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `outage`
--

DROP TABLE IF EXISTS `outage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `outage` (
  `outage_id` varchar(10) NOT NULL,
  `unit_id` varchar(10) DEFAULT NULL,
  `outage_reason` varchar(100) DEFAULT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime DEFAULT NULL,
  `status` varchar(20) NOT NULL,
  PRIMARY KEY (`outage_id`),
  KEY `unit_id` (`unit_id`),
  CONSTRAINT `outage_ibfk_1` FOREIGN KEY (`unit_id`) REFERENCES `generating_unit` (`unit_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `outage`
--

LOCK TABLES `outage` WRITE;
/*!40000 ALTER TABLE `outage` DISABLE KEYS */;
INSERT INTO `outage` VALUES ('O001','U001','Scheduled Maintenance','2026-10-01 08:00:00','2026-10-03 18:00:00','Resolved'),('O002','U002','Inspection','2026-10-05 09:00:00','2026-10-06 17:00:00','Resolved');
/*!40000 ALTER TABLE `outage` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `power_plant`
--

DROP TABLE IF EXISTS `power_plant`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `power_plant` (
  `plant_id` varchar(10) NOT NULL,
  `plant_name` varchar(100) NOT NULL,
  `location` varchar(100) NOT NULL,
  `fuel_type` varchar(50) NOT NULL,
  `capacity_mw` int NOT NULL,
  `status` varchar(20) NOT NULL,
  PRIMARY KEY (`plant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `power_plant`
--

LOCK TABLES `power_plant` WRITE;
/*!40000 ALTER TABLE `power_plant` DISABLE KEYS */;
INSERT INTO `power_plant` VALUES ('PP001','Meghna Power Plant','Dhaka','Natural Gas',500,'Running');
/*!40000 ALTER TABLE `power_plant` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `substation`
--

DROP TABLE IF EXISTS `substation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `substation` (
  `substation_id` varchar(10) NOT NULL,
  `substation_name` varchar(100) NOT NULL,
  `substation_type` varchar(30) NOT NULL,
  `voltage_in_kv` int NOT NULL,
  `voltage_out_kv` int NOT NULL,
  `capacity_mva` int NOT NULL,
  `status` varchar(20) NOT NULL,
  PRIMARY KEY (`substation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `substation`
--

LOCK TABLES `substation` WRITE;
/*!40000 ALTER TABLE `substation` DISABLE KEYS */;
INSERT INTO `substation` VALUES ('DS001','Mirpur Distribution Substation','Distribution',132,33,200,'Active'),('GS001','Dhaka Grid Substation','Grid',230,132,500,'Active');
/*!40000 ALTER TABLE `substation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `transmission_line`
--

DROP TABLE IF EXISTS `transmission_line`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `transmission_line` (
  `line_id` varchar(10) NOT NULL,
  `line_name` varchar(100) NOT NULL,
  `voltage_kv` int NOT NULL,
  `distance_km` int NOT NULL,
  `capacity_mw` int NOT NULL,
  `status` varchar(20) NOT NULL,
  `plant_id` varchar(10) DEFAULT NULL,
  `substation_id` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`line_id`),
  KEY `fk_line_plant` (`plant_id`),
  KEY `fk_line_substation` (`substation_id`),
  CONSTRAINT `fk_line_plant` FOREIGN KEY (`plant_id`) REFERENCES `power_plant` (`plant_id`),
  CONSTRAINT `fk_line_substation` FOREIGN KEY (`substation_id`) REFERENCES `substation` (`substation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `transmission_line`
--

LOCK TABLES `transmission_line` WRITE;
/*!40000 ALTER TABLE `transmission_line` DISABLE KEYS */;
INSERT INTO `transmission_line` VALUES ('TL001','Dhaka Transmission Line',230,75,500,'Active','PP001','GS001');
/*!40000 ALTER TABLE `transmission_line` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `unit_view`
--

DROP TABLE IF EXISTS `unit_view`;
/*!50001 DROP VIEW IF EXISTS `unit_view`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `unit_view` AS SELECT 
 1 AS `unit_id`,
 1 AS `unit_name`,
 1 AS `plant_name`,
 1 AS `capacity_mw`,
 1 AS `status`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'power_plant_db'
--

--
-- Dumping routines for database 'power_plant_db'
--
/*!50003 DROP PROCEDURE IF EXISTS `GetAllPowerPlants` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `GetAllPowerPlants`()
BEGIN
    SELECT *
    FROM power_plant;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `GetTotalGeneration` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `GetTotalGeneration`()
BEGIN
    SELECT
        SUM(generation_mw) AS total_generation_mw
    FROM generation_record;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `GetUnitGeneration` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `GetUnitGeneration`(
    IN p_unit_id VARCHAR(10)
)
BEGIN
    SELECT
        unit_id,
        SUM(generation_mw) AS total_generation_mw
    FROM generation_record
    WHERE unit_id = p_unit_id
    GROUP BY unit_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `unit_view`
--

/*!50001 DROP VIEW IF EXISTS `unit_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `unit_view` AS select `u`.`unit_id` AS `unit_id`,`u`.`unit_name` AS `unit_name`,`p`.`plant_name` AS `plant_name`,`u`.`capacity_mw` AS `capacity_mw`,`u`.`status` AS `status` from (`generating_unit` `u` join `power_plant` `p` on((`u`.`plant_id` = `p`.`plant_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-10-10 22:23:44
