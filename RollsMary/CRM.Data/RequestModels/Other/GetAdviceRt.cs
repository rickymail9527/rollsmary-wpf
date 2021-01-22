using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetAdviceRt : BaseListRt {
        [DataMember]           
        public long pRowID  { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}
