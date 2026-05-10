package com.example.hospital.dto.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Past;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Getter;

import java.time.LocalDate;

@Getter
public class PatientUpdateRequest {
    @Past(message = "Ngày sinh phải là ngày trong quá khứ")
    LocalDate dob;
    @Pattern(
            regexp = "Male|Female",
            message = "Giới tính chỉ được là Male hoặc Female"
    )
    String gender;
    @Size(max = 255, message = "Địa chỉ tối đa 255 ký tự")
    String address;
    @Email(message = "Email không hợp lệ")
    @Size(max = 100, message = "Email tối đa 100 ký tự")
    String email;
}
