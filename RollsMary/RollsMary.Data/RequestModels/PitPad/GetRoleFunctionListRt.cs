using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetRoleFunctionListRt : BaseRt {

        [DataMember]
        public string pUsrId { get; set; }
    }
}