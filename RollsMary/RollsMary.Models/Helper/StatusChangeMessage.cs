using System;

namespace RollsMary.Models {

    public class StatusChangeMessage {

        public string Message { get; set; }

        public long wRowIdKey { get; set; }

        public string wStringKey { get; set; }

        public object wObjKey { get; set; }

        public string FromWindowName { get; set; }

        public string Remark { get; set; }

        public bool IsError { get; set; }

        public Exception ErrorEx { get; set; }

        public bool IsPopup { get; set; }
    }
}