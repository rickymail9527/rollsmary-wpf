using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetMUserByUsrIdRt : BaseRt {

        [DataMember]
        public string wUsrId { get; set; }

        [DataMember]
        public string wLineGrp { get; set; }
    }
}