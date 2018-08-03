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
    public class GetChipIntTmpBatchNoSubmitJobModel : RecordBase {
        public static SqlMetaData[] __metadata;

        [DataMember]
        [ColumnDesc("pYear", SqlDbType.NVarChar, 4, 0, 0, Position = 0)]
        public string pYear { get; set; }

        [DataMember]
        [ColumnDesc("pMonth", SqlDbType.NVarChar, 2, 0, 0, Position = 10)]
        public string pMonth { get; set; }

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