using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetMDContactNotesDtlLstRt : BaseRt {
        [DataMember]
        public long pRefRowID { get; set; }

    }
}
