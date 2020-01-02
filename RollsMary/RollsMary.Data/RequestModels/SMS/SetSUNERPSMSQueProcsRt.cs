using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {
    [DataContract]
    public class SetSUNERPSMSQueProcsRt : BaseRt {
        [DataMember]
        public List<SetSUNERPSMSQueProcsXML> pXML { get; set; }
    }

    public class SetSUNERPSMSQueProcsXML {
        public long RowID { get; set; }
        public long CompNo { get; set; }
        public string SMSType { get; set; }
        public long ReferRID { get; set; }
        public string UUID { get; set; }
        public string JsonRequest { get; set; }
        public string JsonContent { get; set; }
        public char RecStatus { get; set; }
        public DateTime CrtDT { get; set; }
        public long CrtBy { get; set; }
        public DateTime UpdDT { get; set; }
        public long UpdBy { get; set; }
        public string Response { get; set; }
        public int Priority { get; set; }
        public DateTime ActionDT { get; set; }
    }
}
