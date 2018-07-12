using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace RollsMary.Share.Helper {

    public static class ValidatorUtil {
        public static bool IsValid(this object instance, out string message) {
            var _errLst = new List<ValidationResult>();
            bool _isValid = Validator.TryValidateObject(instance, new ValidationContext(instance, null, null), _errLst, true);
            message = _isValid ? null : _errLst[0].ErrorMessage;

            return _isValid;
        }
    }
}