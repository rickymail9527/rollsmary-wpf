using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRollingAndWinLossForThreeMonthRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
