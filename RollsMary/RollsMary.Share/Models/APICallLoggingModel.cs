using System;

namespace RollsMary.Share.Models {
    public class APICallLoggingModel {
        public DateTime RequestTimeUTC { get; set; }

        public string ClientIP { get; set; }

        public string EndPoint { get; set; }

        public string App { get; set; }

        public LoggingDirection Direction { get; set; }

        public string ApiName { get; set; }

        public DateTime ClientRequestTime { get; set; }

        public DateTime ResponseTimeUTC { get; set; }

        public double DurationMS {
            get {
                return (ResponseTimeUTC - RequestTimeUTC).TotalMilliseconds;
            }
        }

        public string RequestBody { get; set; }

        public string ResponseStatus { get; set; }

        public string ResponseBody { get; set; }

        public long UserRID { get; set; }
    }

    public enum LoggingDirection {
        IN,
        OUT
    }

}
