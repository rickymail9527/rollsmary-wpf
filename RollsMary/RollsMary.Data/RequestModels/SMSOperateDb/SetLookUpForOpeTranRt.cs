using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class SetLookUpForOpeTranRt : BaseRt {
        [DataMember]
        public string pOperateSite { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public decimal pOperateSiteTax { get; set; }
    }
}
