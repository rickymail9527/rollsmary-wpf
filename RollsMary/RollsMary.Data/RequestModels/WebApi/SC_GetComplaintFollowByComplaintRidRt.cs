using System.Runtime.Serialization;
// 2.8 Get Group Advice And Requirement (CRM) - Part B
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_GetComplaintFollowByComplaintRidRt {        
        [DataMember]
        public long pComplaintRid { get; set; }
    }

}
