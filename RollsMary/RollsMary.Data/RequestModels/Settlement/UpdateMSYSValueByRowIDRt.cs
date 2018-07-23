using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class UpdateMSYSValueByRowIDRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public long pRowId { get; set; }

        [DataMember]
        public string pValue { get; set; }
    }
}