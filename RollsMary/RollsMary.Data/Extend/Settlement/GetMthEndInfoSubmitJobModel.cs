using AcsFabric.Data;
using AcsFabric.Data.Attributes;
using AcsFabric.Data.Helper;
using Microsoft.SqlServer.Server;
using System.Collections.Generic;
using System.Data;
using System.Runtime.Serialization;

namespace RollsMary.Data.Extension.Settlement {

    public class GetMthEndInfoSubmitJobModel : RecordBase {
        public static SqlMetaData[] __metadata;

        [DataMember]
        [ColumnDesc("pCompNo", SqlDbType.Int, 4, 0, 0, Position = 0)]
        public int? pCompNo { get; set; }

        [DataMember]
        [ColumnDesc("pYearMth", SqlDbType.NVarChar, 8, 0, 0, Position = 10)]
        public string pYearMth { get; set; }

        [DataMember]
        [ColumnDesc("pAgentCodeIn", SqlDbType.NVarChar, 18, 0, 0, Position = 20)]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        [ColumnDesc("pLineGrp", SqlDbType.NVarChar, 10, 0, 0, Position = 30)]
        public string pLineGrp { get; set; }

        [DataMember]
        [ColumnDesc("pTranType", SqlDbType.NVarChar, 1, 0, 0, Position = 40)]
        public string pTranType { get; set; }

        [DataMember]
        [ColumnDesc("pIsSummary", SqlDbType.NVarChar, 1, 23, 3, Position = 50)]
        public string pIsSummary { get; set; }

        [DataMember]
        [ColumnDesc("pCreateRec", SqlDbType.NVarChar, 1, 0, 0, Position = 60)]
        public string pCreateRec { get; set; }

        [DataMember]
        [ColumnDesc("pTryRunMode", SqlDbType.NVarChar, 2, 0, 0, Position = 70)]
        public string pTryRunMode { get; set; }

        [DataMember]
        [ColumnDesc("pLocationGrp", SqlDbType.NVarChar, 15, 0, 0, Position = 80)]
        public string pLocationGrp { get; set; }

        [DataMember]
        [ColumnDesc("pGlobalPointFxRate", SqlDbType.Decimal, 8, 19, 0, Position = 90)]
        public decimal? pGlobalPointFxRate { get; set; }

        [DataMember]
        [ColumnDesc("pFxRate_ForeignToHKD", SqlDbType.Decimal, 8, 19, 0, Position = 100)]
        public decimal? pFxRate_ForeignToHKD { get; set; }

        [DataMember]
        [ColumnDesc("pCurrFxRateLst", SqlDbType.NVarChar, -1, 19, 0, Position = 110)]
        public string pCurrFxRateLst { get; set; }

        [DataMember]
        [ColumnDesc("pUpdBy", SqlDbType.BigInt, 8, 19, 0, Position = 120)]
        public long? pUpdBy { get; set; }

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
                    new SqlMetaData("pCompNo", SqlDbType.Int),
                    new SqlMetaData("pYearMth", SqlDbType.NVarChar, 8),
                    new SqlMetaData("pAgentCodeIn", SqlDbType.NVarChar, 18),
                    new SqlMetaData("pLineGrp", SqlDbType.NVarChar, 10),
                    new SqlMetaData("pTranType", SqlDbType.NVarChar,1),
                    new SqlMetaData("pIsSummary", SqlDbType.NVarChar,1),
                    new SqlMetaData("pCreateRec", SqlDbType.NVarChar,1),
                    new SqlMetaData("pTryRunMode", SqlDbType.NVarChar, 1),
                    new SqlMetaData("pLocationGrp", SqlDbType.NVarChar, 15),
                    new SqlMetaData("pGlobalPointFxRate", SqlDbType.Decimal),
                    new SqlMetaData("pFxRate_ForeignToHKD", SqlDbType.Decimal),
                    new SqlMetaData("pCurrFxRateLst", SqlDbType.NVarChar, 3000),
                    new SqlMetaData("pUpdBy", SqlDbType.BigInt),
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