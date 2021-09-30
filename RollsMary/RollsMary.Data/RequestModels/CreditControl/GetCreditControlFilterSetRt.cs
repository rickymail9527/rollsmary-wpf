using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlFilterSetRt : BaseListRt {

        [DataMember]
        public int pVersionNumber { get; set; }

    }
}