using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class CallCreateLiveGameAdmissionRp : BaseRp {
        [DataMember]
        public long wAdmissionID { get; set; }
    }
}