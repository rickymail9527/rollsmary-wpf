using System;
using System.Runtime.Serialization;
using RollsMary.Share.Models.SMS;
namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetUsrSMSTelRt : BaseSMSRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pCustomerRid { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pSMSType { get; set; }
    }
}