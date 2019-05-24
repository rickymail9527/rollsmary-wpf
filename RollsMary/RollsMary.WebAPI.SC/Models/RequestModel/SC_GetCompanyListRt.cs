using System.Runtime.Serialization;
// 2.7 Get  Complaint Type (CRM)
namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    [DataContract]
    public class SC_GetCompanyListRt
    {
        [DataMember]
        public string wLangCd { get; set; }
    }

}

