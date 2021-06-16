using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetRoleFunctionList_ByFunctionCdRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pFunctionCd { get; set; }

        [DataMember]
        public string pParentCd { get; set; }

        [DataMember]
        public string pActionType { get; set; }
    }
}