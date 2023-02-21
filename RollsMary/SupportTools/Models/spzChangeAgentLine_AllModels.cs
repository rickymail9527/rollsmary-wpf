using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace RollexSupportTools.Models {

    public class SpzChangeAgentLine_AllModel {
        [Required]
        [Display(Name = "Agent Code In")]
        [DataType(DataType.Text)]
        public string wAgentCodeIn { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "Old Agent Code")]
        public string wOldAgentCode { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "New Agent Code")]
        public string wNewAgentCode { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "New Agent Code Upper")]
        public string wNewAgentCodeUpper { get; set; }

        [Required]
        [Display(Name = "Effective Year Month")]
        [DataType(DataType.Text)]
        public string wEffYearMth { get; set; }

        [Required]
        [Display(Name = "New Agent Level")]
        [DataType(DataType.Text)]
        public string wNewAgentLevel { get; set; }

        [Required]
        [Display(Name = "New Share Level")]
        [DataType(DataType.Text)]
        public int wNewShareLevel { get; set; }
    }
}