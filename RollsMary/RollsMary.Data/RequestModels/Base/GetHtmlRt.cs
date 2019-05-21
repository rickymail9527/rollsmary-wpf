using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetHtmlRt : BaseRt {

        [DataMember]
        public string pQueryStr { get; set; }

        [DataMember]
        public string pType { get; set; }
       
    }
}