using System.Runtime.Serialization;
// 2.8 Get Group Advice And Requirement (CRM) - Part B
namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    [DataContract]
    public class SC_GetTaskSheetByRelatedRidRt
    {
        [DataMember]
        public string pRelatedType { get; set; }
        [DataMember]
        public long pRelatedRid { get; set; }
    }

}
