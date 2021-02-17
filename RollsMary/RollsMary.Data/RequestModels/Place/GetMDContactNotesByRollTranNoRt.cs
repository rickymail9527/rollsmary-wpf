using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetMDContactNotesByRollTranNoRt : BaseRt {


        [DataMember]
        public string pRollTranNo { get; set; }
    }
}
