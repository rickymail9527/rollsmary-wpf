using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetRoleFunctionListRt : BaseRt {

        [DataMember]
        public string pUsrId { get; set; }
    }
}