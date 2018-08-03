using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {

    [DataContract]
    public class GetKPIReturnMCommSetRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }
        [DataMember]
        public string pRole { get; set; }

    }
}
