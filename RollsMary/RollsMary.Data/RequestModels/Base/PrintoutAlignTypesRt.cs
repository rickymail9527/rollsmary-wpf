using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class PrintoutAlignTypesRt {

        [DataMember]
        public string key { get; set; }

        [DataMember]
        public long RowId { get; set; }

        [DataMember]
        public int Left { get; set; }

        [DataMember]
        public int Top { get; set; }

        [DataMember]
        public int FontSize { get; set; }

        //[DataMember]
        //public string Value { get; set; }//value of object's filed

        [DataMember]
        public string Content { get; set; }//display content of object's filed

        [DataMember]
        public string wCompGroupID { get; set; }

        [DataMember]
        public int wCompNo { get; set; }
        
        [DataMember]
        public string wCageCodeIn { get; set; }

        [DataMember]
        public string wLineGrp { get; set; }

        [DataMember]
        public string wTableName { get; set; }

        [DataMember]
        public string wFieldName { get; set; }

        [DataMember]
        public char? wIsHeader { get; set; }

        [DataMember]
        public int? wWidth { get; set; }

        [DataMember]
        public int? wHeight { get; set; }

        [DataMember]
        public string wConverter { get; set; }

        [DataMember]
        public string wConverterParam { get; set; }

        [DataMember]
        public string wStringFormat { get; set; }


    }
}