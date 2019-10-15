using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetMDContactNotesByRefRIDRt : BaseRt {


        [DataMember]
        public long? pRefRID { get; set; }

        [DataMember]
        public string pRefTable { get; set; }
    }
}
