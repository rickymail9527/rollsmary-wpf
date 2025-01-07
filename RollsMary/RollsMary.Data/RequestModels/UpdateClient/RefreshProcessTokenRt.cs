using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.UpdateClient {
    [DataContract]
    public class RefreshProcessTokenRt : BaseRt {
        [DataMember]
        public long pSerialNumber { get; set; }
        [DataMember]
        public string pProcessToken { get; set; }
    }
}
