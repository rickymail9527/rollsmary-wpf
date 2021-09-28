using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class SetProcessSMSRt : BaseSMSListRt {
        [DataMember]
        public List<eSMSExten> pDataSMS { get; set; }
        [DataMember]
        public List<eSMSMessage> pDataSMSMsg { get; set; }
        [DataMember]
        public char? pActionType { get; set; }
        [DataMember]
        public int? pMainCompNo { get; set; }
        [DataMember]
        public string pNonceToken { get; set; }
    }

    [DataContract]
    public class eSMSExten {
        [DataMember]
        public long? RowID { get; set; }
        [DataMember]
        public int? wCompNo { get; set; }
        [DataMember]
        public string wCageCodeIn { get; set; }
        [DataMember]
        public DateTime? wDate { get; set; }
        [DataMember]
        public DateTime? wCurDateTime { get; set; }
        [DataMember]
        public string wShift { get; set; }
        [DataMember]
        public string wSendGrp { get; set; }
        [DataMember]
        public string wMessage { get; set; }
        [DataMember]
        public DateTime? wSendDateTime { get; set; }
        [DataMember]
        public string wType { get; set; }
        [DataMember]
        public string wLineGrp { get; set; }
        [DataMember]
        public string wStatus { get; set; }
        [DataMember]
        public long? wUpdBy { get; set; }
        [DataMember]
        public DateTime? wUpdDt { get; set; }
        [DataMember]
        public string wRelatedAgentCodeIn { get; set; }
        [DataMember]
        public int? wRoomId { get; set; }
        [DataMember]
        public char? wIsSentUpLvl { get; set; }
        [DataMember]
        public string wBatchNo { get; set; }
        [DataMember]
        public int? wAgentLevel { get; set; }
        [DataMember]
        public long? wReferRid { get; set; }
        [DataMember]
        public DateTime? wActionDt { get; set; }
        [DataMember]
        public string wCRMTel { get; set; }
    }
    [DataContract]
    public class eSMSMessage {
        [DataMember]
        public long? wRefRowID { get; set; }
        [DataMember]
        public string wLang { get; set; }
        [DataMember]
        public string wMessage { get; set; }
    }
}
