using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetFunctionSearchPanelRt : BaseRt {

        [DataMember]
        public string pFunctionCd { get; set; }

    }
}