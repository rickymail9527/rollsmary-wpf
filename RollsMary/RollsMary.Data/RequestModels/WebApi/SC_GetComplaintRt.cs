using System.Runtime.Serialization;
// 2.9 Get Complaint And Follow (CRM) header
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_GetComplaintRt {
        [DataMember]
        public long RowID { get; set; }
    }

}
