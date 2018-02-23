using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetRollingAgentForMonthlyAdjustRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pYearMonth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}