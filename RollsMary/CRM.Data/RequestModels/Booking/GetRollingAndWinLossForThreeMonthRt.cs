using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRollingAndWinLossForThreeMonthRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
