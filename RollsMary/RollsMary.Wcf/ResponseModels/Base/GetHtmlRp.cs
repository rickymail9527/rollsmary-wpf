using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetHtmlRp : BaseRp {

        [DataMember]
        public string HtmlStr { get; set; }
    }
}