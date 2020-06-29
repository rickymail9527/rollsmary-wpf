using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.General;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    [Validator(typeof(SetGeneralDocumentsRtValidator))]
    public class SetGeneralDocumentsRt : SetDocumentsRt {
        [JsonProperty("refRID")]
        public long RefRID { get; set; }

        public SetGeneralDocumentsRt() {

        }

        public SetGeneralDocumentsRt(bool pIsUpdateAllow) : base(pIsUpdateAllow) {

        }
    }
}