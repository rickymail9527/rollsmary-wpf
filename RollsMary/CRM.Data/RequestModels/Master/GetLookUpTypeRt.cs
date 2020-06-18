using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetLookUpTypeRt : BaseRt {
        [DataMember]
        public char? pStatus { get; set; }
    }
}
