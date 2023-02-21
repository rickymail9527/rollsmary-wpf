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
        public List<OperateTableHisModel> operate_table_his_lst { get; set; }
    }


    [DataContract]
    public class OperateTableHisModel {
        [DataMember]
        public long row_id { get; set; }
        [DataMember]
        public long operate_tran_rid { get; set; }
        [DataMember]
        public DateTime cur_datetime { get; set; }
        [DataMember]
        public string table_name { get; set; }
        [DataMember]
        public string table_limit { get; set; }
        [DataMember]
        public string table_amt { get; set; }
        [DataMember]
        public decimal winloss { get; set; }
        [DataMember]
        public decimal rolling { get; set; }
        [DataMember]
        public char status { get; set; }
        [DataMember]
        public long update_by { get; set; }
        [DataMember]
        public DateTime update_datetime { get; set; }
        [DataMember]
        public char record_state { get; set; }
    }

    [DataContract]
    public class OperateTableHisXmlModel {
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
