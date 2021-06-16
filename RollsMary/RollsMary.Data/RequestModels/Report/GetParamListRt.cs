using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Report {

    [DataContract]
    public class GetParamListRt : BaseRt {

        [DataMember]
        public string pFunctionCd { get; set; }
    }
}