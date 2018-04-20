using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace CRM.Booking.Helper {

    public static class ValidatorUtil {

        public static bool IsValid(this object instance, out string message) {
            List<ValidationResult> errors = new List<ValidationResult>();
            bool isValid = Validator.TryValidateObject(instance, new ValidationContext(instance, null, null), errors, true);
            message = isValid ? null : errors[0].ErrorMessage;

            return isValid;
        }
    }
}