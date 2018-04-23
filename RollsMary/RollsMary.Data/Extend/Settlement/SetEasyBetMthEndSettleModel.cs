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
    public class SetEasyBetMthEndSettleModel : RecordBase {
        public static SqlMetaData[] __metadata;

        [DataMember]
        [ColumnDesc("pYearMth", SqlDbType.NVarChar, 6, 0, 0, Position = 0)]
        public string pYearMth { get; set; }

        [DataMember]
        [ColumnDesc("pUpdBy", SqlDbType.BigInt, 8, 19, 0, Position = 50)]
        public long? pUpdBy { get; set; }

        [DataMember]
        [ColumnDesc("pUpdDt", SqlDbType.DateTime, 8, 23, 3, Position = 60)]
        public DateTime? pUpdDt { get; set; }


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
                    new SqlMetaData("pYearMth", SqlDbType.NVarChar, 6),
                    new SqlMetaData("pUpdBy", SqlDbType.BigInt),
                    new SqlMetaData("pUpdDt", SqlDbType.DateTime),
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