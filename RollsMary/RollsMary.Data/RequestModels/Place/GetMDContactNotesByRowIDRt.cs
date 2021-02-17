using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetMDContactNotesByRowIDRt : BaseRt {


        [DataMember]
        public long pRowID { get; set; }
    }
}
