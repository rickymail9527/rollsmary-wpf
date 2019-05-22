using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class SendOpTeleBetMonitoringSMSRt : BaseRt {
        [DataMember]
        public long pAdmissionID { get; set; }
    }
}
