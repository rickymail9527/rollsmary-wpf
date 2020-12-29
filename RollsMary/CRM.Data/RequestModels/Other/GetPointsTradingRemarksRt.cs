using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetPointsTradingRemarksRt : BaseListRt {
        [DataMember]           
        public long? pRowID { get; set; }
       
    }
}
