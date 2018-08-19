using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetBirthdayReportRt : BaseRt {

        [DataMember]
        public string wReportToken { get; set; }
    }
}
