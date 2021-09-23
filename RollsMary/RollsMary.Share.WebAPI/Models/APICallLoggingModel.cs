using System;

namespace RollsMary.Share.WebAPI.Models {
    public class APICallLoggingModel {
        public DateTime RequestTimeUTC { get; set; }

        public string ClientIP { get; set; }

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

        public decimal ResponseStatus { get; set; }

        public string RequestHeader { get; set; }
        public string ResponseBody { get; set; }

        public long UserRID { get; set; }

        // 視乎情況要用既 key field, SCM => AdmissionID
        public string AdditionalKey { get; set; }

        public int ErrCode { get; set; }

        public string ErrMsg { get; set; }

        public string Authorization { get; set; }

        public string DeviceTag { get; set; }

        public string DeviceType { get; set; }


    }

    public enum LoggingDirection {
        IN,
        OUT
    }

}
