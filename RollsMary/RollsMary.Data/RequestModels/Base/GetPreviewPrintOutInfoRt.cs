using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetPreviewPrintOutInfoRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
