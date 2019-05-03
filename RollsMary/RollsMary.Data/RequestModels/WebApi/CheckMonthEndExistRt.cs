using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class CheckMonthEndExistRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pPeriodCodeIn { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}