using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetRoleFunctionList_ByTypeRt : BaseRt {

        [DataMember]
        public string pUsrId { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}