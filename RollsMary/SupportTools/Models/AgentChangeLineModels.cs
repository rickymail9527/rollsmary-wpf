using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace RollexSupportTools.Models {

    public class ExternalAgentChangeLineModel {
        public string ReturnUrl { get; set; }
    }

    public class AgentChangeLineModel {

        [Required]
        [Display(Name = "txtAgentCode", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public string AgentCode { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtUpperAgentCode", ResourceType = typeof(Resources.Lang))]
        public string UpperLineAgentCode { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtPrefixOld", ResourceType = typeof(Resources.Lang))]
        public string PrefixOld { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtPrefixNew", ResourceType = typeof(Resources.Lang))]
        public string PrefixNew { get; set; }

        //spz model
        [Required]
        [Display(Name = "txtAgentCodeIn", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public string wAgentCodeIn { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtOldAgentCode", ResourceType = typeof(Resources.Lang))]
        public string wOldAgentCode { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtNewAgentCode", ResourceType = typeof(Resources.Lang))]
        public string wNewAgentCode { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtUpperAgentCode", ResourceType = typeof(Resources.Lang))]
        public string wNewAgentCodeUpper { get; set; }

        [Required]
        [Display(Name = "txtEffectiveYearMth", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public string wEffYearMth { get; set; }

        [Required]
        [Display(Name = "txtNewAgentLevel", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public int? wNewAgentLevel { get; set; }

        [Required]
        [Display(Name = "txtNewShareLevel", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public int wNewShareLevel { get; set; }
    }
}