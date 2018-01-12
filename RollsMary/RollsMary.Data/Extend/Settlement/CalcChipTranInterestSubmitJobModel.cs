using AcsFabric.Data;
using AcsFabric.Data.Attributes;
using AcsFabric.Data.Helper;
using Microsoft.SqlServer.Server;
using System;
using System.Collections.Generic;
using System.Data;
using System.Runtime.Serialization;

namespace RollsMary.Data.Extension.Settlement {

    [DataContract]
    public class CalcChipTranInterestSubmitJobModel : RecordBase {
        public static SqlMetaData[] __metadata;

        [DataMember]
        [ColumnDesc("pYear", SqlDbType.NVarChar, 4, 0, 0, Position = 0)]
        public string pYear { get; set; }

        [DataMember]
        [ColumnDesc("pMonth", SqlDbType.NVarChar, 2, 0, 0, Position = 10)]
        public string pMonth { get; set; }

        [DataMember]
        [ColumnDesc("pConfirmUpdate", SqlDbType.NVarChar, 1, 0, 0, Position = 20)]
        public string pConfirmUpdate { get; set; }

        [DataMember]
        [ColumnDesc("pGenerateData", SqlDbType.NVarChar, 1, 0, 0, Position = 30)]
        public string pGenerateData { get; set; }

        [DataMember]
        [ColumnDesc("pRowCompNo", SqlDbType.Int, 4, 0, 0, Position = 40)]
        public int? pRowCompNo { get; set; }

        [DataMember]
        [ColumnDesc("pUpdBy", SqlDbType.BigInt, 8, 19, 0, Position = 50)]
        public long? pUpdBy { get; set; }

        [DataMember]
        [ColumnDesc("pUpdDt", SqlDbType.DateTime, 8, 23, 3, Position = 60)]
        public DateTime? pUpdDt { get; set; }

        [DataMember]
        [ColumnDesc("pViewOnly", SqlDbType.NVarChar, 1, 0, 0, Position = 30)]
        public string pViewOnly { get; set; }

        [DataMember]
        [ColumnDesc("pAgentCodeIn", SqlDbType.NVarChar, 18, 0, 0, Position = 30)]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        [ColumnDesc("pUserLineGrp", SqlDbType.NVarChar, 10, 0, 0, Position = 30)]
        public string pUserLineGrp { get; set; }

        [DataMember]
        [ColumnDesc("pBatchNo", SqlDbType.NVarChar, 17, 0, 0, Position = 30)]
        public string pBatchNo { get; set; }

        public static SqlMetaData[] SqlDataRecordMetaData {
            get {
                InitSqlDataRecordMetaData();
                return __metadata;
            }
        }

        public static void InitSqlDataRecordMetaData() {
            if (__metadata == null) {

                #region Define SqlDataRecord meta data

                __metadata = new SqlMetaData[]
                {
                    new SqlMetaData("pYear", SqlDbType.NVarChar, 4),
                    new SqlMetaData("pMonth", SqlDbType.NVarChar, 2),
                    new SqlMetaData("pConfirmUpdate", SqlDbType.NVarChar, 1),
                    new SqlMetaData("pGenerateData", SqlDbType.NVarChar, 1),
                    new SqlMetaData("pRowCompNo", SqlDbType.Int),
                    new SqlMetaData("pUpdBy", SqlDbType.BigInt),
                    new SqlMetaData("pUpdDt", SqlDbType.DateTime),
                    new SqlMetaData("pUserLineGrp", SqlDbType.NVarChar, 10),
                };

                #endregion Define SqlDataRecord meta data
            }
        }

        public static SqlDataRecord ToSqlDataRecord<T>(T pRow) where T : class {
            return Transform.ToSqlDataRecord<T>(pRow, SqlDataRecordMetaData);
        }

        public static List<SqlDataRecord> ToSqlDataRecordList<T>(T pRow) where T : class {
            return Transform.ToSqlDataRecordList<T>(pRow, SqlDataRecordMetaData);
        }

        public static List<SqlDataRecord> ToSqlDataRecordList<T>(List<T> pRows) where T : class {
            return Transform.ToSqlDataRecordList<T>(pRows, SqlDataRecordMetaData);
        }
    }
}