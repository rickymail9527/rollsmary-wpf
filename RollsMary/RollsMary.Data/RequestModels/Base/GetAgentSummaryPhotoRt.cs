using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAgentSummaryPhotoRt : BaseRt {
        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public string pSizeType { get; set; }
    }
}
