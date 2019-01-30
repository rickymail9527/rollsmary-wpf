using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public class GetFilterParamLstRt : BaseRt {

        [DataMember]
        public string pFunctionCd { get; set; }
    }
}
