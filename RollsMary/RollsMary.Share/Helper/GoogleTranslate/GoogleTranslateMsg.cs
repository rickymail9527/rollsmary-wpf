using System.Collections.Generic;

namespace RollsMary.Share.Helper.GoogleTranslate {
    public class GoogleTranslateMsg {
        public GoogleTranslateData data;
        public GoogleTranslateError error;
    }

    public class GoogleTranslateData {
        public List<GoogleTranslateTranslations> translations;
    }

    public class GoogleTranslateTranslations {
        public string translatedText;
        public string detectedSourceLanguage;
    }

    public class GoogleTranslateError {
        public int code;
        public string message;
        public List<GoogleTranslateErrors> errors;
        public string status;
    }

    public class GoogleTranslateErrors {
        public string message;
        public string domain;
        public string reason;
    }
}
