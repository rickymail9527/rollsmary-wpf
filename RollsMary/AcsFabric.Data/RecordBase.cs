using AcsFabric.Data.Attributes;
using System;
using System.Data;
using System.Runtime.Serialization;

namespace AcsFabric.Data {

    internal interface IRecordBase {

        // long? RowId { get; set; }
        int? RecordNum { get; set; }

        string RecordState { get; set; }

        bool IsNew();

        /*
        string SessionToken { get; set; }
        string StampDate { get; set; }
        int? StampUser { get; set; }
        string StampUserName { get; set; }
         */
    }

    [Serializable]
    [DataContract]
    public class RecordBase : IRecordBase {

        public string this[string name] {
            get {
                return "";
            }
        }

        /*
        [DataMember]
        [ColumnDesc("RowId", SqlDbType.BigInt, 4, 10, 0, Position = 0)]
        [UI("numberfield", ForGrid = false, ForForm = false)]
        public long? RowID { get; set; }
        */

        //[DataMember]
        /// <summary>
        /// RecordState: added, modified, deleted, detached, unchanged
        /// </summary>
        [ColumnDesc("wRecordState", SqlDbType.Char, Position = 9040)]
        [UI(ForGrid = false, ForForm = false)]
        public string RecordState { get; set; }

        //[DataMember]
        [ColumnDesc("wRecordNum", true, Position = 9050)]
        [UI(ForGrid = false, ForForm = false)]
        public int? RecordNum { get; set; }

        [DataMember]
        [ColumnDesc("wSelected", SqlDbType.Int, 8, 23, 3, Position = 9060)]
        [UI(ForGrid = true, ForForm = false)]
        public int Selected { get; set; }

        public bool IsNew() {
            return (RecordState == "new");
        }

        /* Not used for rollex
        [DataMember]
        [ColumnDesc("wStampDate", SqlDbType.DateTime, 8, 23, 3, Position = 9010)]
        [UI("datefield", ForGrid = false, ForForm = true)]
        public string StampDate { get; set; }

        [DataMember]
        [ColumnDesc("wStampUser", SqlDbType.Int, 4, 10, 0, Position = 9020)]
        [UI("textfield", ForGrid = false, ForForm = true)]
        public int? StampUser { get; set; }

        [DataMember]
        [ColumnDesc("wSessionToken", SqlDbType.VarChar, 50, 0, 0, Position = 9030)]
        [UI("textfield", ForGrid = false, ForForm = false)]
        public string SessionToken { get; set; }

        [DataMember]
        [ColumnDesc("wStampUserName", SqlDbType.NVarChar, 50, 0, 0, Position = 10000, DisplayOnly = false)]
        [UI(ForGrid = false, ForForm = true)]
        public string StampUserName { get; set; }
        */
    }
}