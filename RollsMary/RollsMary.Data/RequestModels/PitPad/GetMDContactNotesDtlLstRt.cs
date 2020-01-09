using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class GetMDContactNotesDtlLstRt : BaseRt {
        [DataMember]
        public long pRefRowID { get; set; }

    }
}
