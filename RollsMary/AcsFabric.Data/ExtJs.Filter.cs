using System;
using System.Runtime.Serialization;

namespace AcsFabric.Data.ExtJs {

    [Serializable]
    [DataContract]
    public class Filter {

        [DataMember]
        public string property { get; set; }

        [DataMember]
        public string value { get; set; }
    }
}