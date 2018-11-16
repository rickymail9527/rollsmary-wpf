using System.Runtime.Serialization;
// 2.7 Get  Complaint Type (CRM)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_GetCompanyListRt {      
        [DataMember]
        public string wLangCd { get; set; }
    }

}
