namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    public class SetCreditControlCompDocumentsRt : SetGeneralDocumentsRt {
        public SetCreditControlCompDocumentsRt() : base(true) {
            DocType = OptionListKey.CREDIT_DOC_TYPE;
        }
    }
}