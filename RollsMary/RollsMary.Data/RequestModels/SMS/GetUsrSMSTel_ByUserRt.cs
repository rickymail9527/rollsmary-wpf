using System;
using System.Runtime.Serialization;
using RollsMary.Share.Models.SMS;
namespace RollsMary.Data.RequestModels.SMS {

    [DataContract]
    public class GetUsrSMSTel_ByUserRt : BaseSMSRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pCustomerRid { get; set; }
       
    }
}