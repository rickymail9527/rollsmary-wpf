using System.Runtime.Serialization;
// 2.1 Get Service Counter (CRM)
namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    [DataContract]
    public class SC_GetDepartmentRt
    {
        [DataMember]
        public string wCode { get; set; }
        [DataMember]
        public string wLangCd { get; set; }
    }

}
