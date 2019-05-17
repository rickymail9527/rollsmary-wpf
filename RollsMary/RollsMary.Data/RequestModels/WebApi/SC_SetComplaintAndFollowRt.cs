using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_SetComplaintAndFollowRt : BaseRt {
        [DataMember]
        public List<SC_ComplaintModel> Complaint_Data { get; set; }
        [DataMember]
        public List<SC_ComplaintFollowModel> Follow_Data { get; set; }
    }
}