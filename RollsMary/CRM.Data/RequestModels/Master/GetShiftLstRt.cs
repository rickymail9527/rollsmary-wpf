using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetShiftLstRt : BaseListRt {
        [DataMember]
        public char pStatus { get; set; }
    }
}