using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetFunctionFilterRt : BaseRt {

        [DataMember]
        public string pFunctionCd { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pDept { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }
}