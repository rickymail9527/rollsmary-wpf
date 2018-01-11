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
    public class BTMApiResponseObj {
      
        [XmlElement("ResponseCode")]
        public string ResponseCode { get; set; }

        [XmlElement("Total")]
        public string Total { get; set; }

        [XmlElement("TotalPage")]
        public string TotalPage { get; set; }
        
        [XmlElement("Data", Type = typeof(CardData))]
        public List<CardData> CardLst { get; set; }

        [XmlElement("ErrorCode")]
        public string ErrorCode { get; set; }
        [XmlElement("Message")]
        public string Message { get; set; }
        
        public BTMApiResponseObj() {
            ResponseCode = "";
            Total = "";
            TotalPage = "";
            //Data = null;
            //ErrorCode = "";
            //Message = "";
            CardLst = new List<CardData>();
        }
        
        
    }
    [Serializable]
    public class CardData {
        [XmlElement("Rec", Type =typeof(Rec))]
        public List<Rec> Rec { get; set; }
    }

    [Serializable]
    public class Rec {
        [XmlElement("CardNo")]
        public string wCardNo { get; set; }
    }

    /*
    [Serializable()]
    [System.Xml.Serialization.XmlRoot("ResultSet")]
    public class BTMApiResponseObj {     
       
        public class ResultSet {
            [XmlArrayItem("ResponseCode")]
            [XmlArrayItem("Total")]
            [XmlArrayItem("TotalPage")]
            [XmlArrayItem("Message")]
            [XmlArrayItem("Data", typeof(Data))]
            public Data[] Data { get; set; }

        }
        [Serializable()]
        public class Data {
            [System.Xml.Serialization.XmlElement("CardNo")]
            public string CardNo { get; set; }
        }

    }
    */
}
