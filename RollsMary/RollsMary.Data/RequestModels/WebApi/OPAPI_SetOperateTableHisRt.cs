using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OPAPI_SetOperateTableHisRt : BaseRt {

        //[DataMember]
        //public string pXMLStr { get; set; }

        [DataMember]
        public List<OperateTableHisModel> pOperateTableHisLst { get; set; }
    }

    [DataContract]
    public class OperateTableHisModel {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public long wOperateTranRID { get; set; }
        [DataMember]
        public DateTime wCurDateTime { get; set; }
        [DataMember]
        public string wTableName { get; set; }
        [DataMember]
        public string wTableLimit { get; set; }
        [DataMember]
        public string wTableAmt { get; set; }
        [DataMember]
        public decimal wWinLoss { get; set; }
        [DataMember]
        public decimal wRolling { get; set; }
        [DataMember]
        public char wStatus { get; set; }
        [DataMember]
        public long wUpdBy { get; set; }
        [DataMember]
        public DateTime wUpdDt { get; set; }
        [DataMember]
        public char RecordState { get; set; }
    }
}
