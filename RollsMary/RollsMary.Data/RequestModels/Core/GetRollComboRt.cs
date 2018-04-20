using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetRollComboRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }
    }
}