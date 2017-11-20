using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Web;
using System.Xml.Serialization;

namespace RollsMary.Share.Models {

    [Serializable]
    [XmlRoot("ResultSet")]
    public class EMIBTMApiResponseBase {
        [XmlElement("ResponseCode")]
        public string ResponseCode { get; set; }
        [XmlElement("ErrorCode")]
        public string ErrorCode { get; set; }
        [XmlElement("Message")]
        public string Message { get; set; }
    }

    [Serializable]
    [XmlRoot("ResultSet")]
    public class CreateCardResponseModel : EMIBTMApiResponseBase {
        [XmlElement("CardNo")]
        public string CardNo { get; set; }
    }

    [Serializable]
    [XmlRoot("ResultSet")]
    public class CardTransferResponseModel : EMIBTMApiResponseBase {
        [XmlElement("NewCardNo")]
        public string NewCardNo { get; set; }
        [XmlElement("OldCardNo")]
        public string OldCardNo { get; set; }
    }
}
