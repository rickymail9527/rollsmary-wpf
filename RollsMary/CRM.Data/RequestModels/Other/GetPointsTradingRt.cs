using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetPointsTradingRt : BaseListRt {
        [DataMember]           
        public long pRowID  { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
        [DataMember]
        public char pStatus { get; set; }
    }
}
