using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class GetMDContactNotesByRollTranNoRt : BaseRt {


        [DataMember]
        public string pRollTranNo { get; set; }
    }
}
