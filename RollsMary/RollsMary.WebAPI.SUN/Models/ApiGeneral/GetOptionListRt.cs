using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral
{
    [Validator(typeof(GetOptionListRtValidator))]
    public class GetOptionListRt
    {
        [JsonProperty("keys")]
        public List<OptionListKey> Keys { get; set; }
    }
}