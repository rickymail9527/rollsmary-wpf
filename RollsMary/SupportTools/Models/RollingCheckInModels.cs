using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace RollexSupportTools.Models {

    public class RollingCheckInModel {

        [Required]
        [Display(Name = "txtCompNo", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public int wCompNo { get; set; }

        [Required]
        [Display(Name = "txtAgentCodeIn", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public string wAgentCodeIn { get; set; }

        [Required]
        [Display(Name = "txtAgentCode", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.Text)]
        public string wAgentCode { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtCName", ResourceType = typeof(Resources.Lang))]
        public string wCName { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtCageCodeIn", ResourceType = typeof(Resources.Lang))]
        public string wCageCodeIn { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtTransaction", ResourceType = typeof(Resources.Lang))]
        public string wTranNo { get; set; }

        [Required]
        [DataType(DataType.DateTime)]
        [Display(Name = "txtInDateTime", ResourceType = typeof(Resources.Lang))]
        public string wInDateTime { get; set; }

        //spz model
        [Required]
        [Display(Name = "txtOutDateTime", ResourceType = typeof(Resources.Lang))]
        [DataType(DataType.DateTime)]
        public string wOutDateTime { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtRolling", ResourceType = typeof(Resources.Lang))]
        public double wRolling { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtCounterStatus", ResourceType = typeof(Resources.Lang))]
        public string wStatus { get; set; }

        [Required]
        [DataType(DataType.Text)]
        [Display(Name = "txtPlaceStatus", ResourceType = typeof(Resources.Lang))]
        public string wStatus_Place { get; set; }
    }
}