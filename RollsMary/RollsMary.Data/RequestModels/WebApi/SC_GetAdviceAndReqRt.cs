using System.Runtime.Serialization;
// 2.8 Get Group Advice And Requirement (CRM)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_GetAdviceAndReqRt {
        [DataMember]
        public long RowID { get; set; }
    }

}
