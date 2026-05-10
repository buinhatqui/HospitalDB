package com.example.hospital.dto.request;

import jakarta.validation.constraints.*;
import lombok.Getter;

import java.time.LocalDate;

@Getter
public class PatientCreateRequest {
    @NotBlank(message = "Mã bệnh nhân không được để trống")
    String id;
    @NotBlank(message = "Tên bệnh nhân không được để trống")
    @Size(max = 100, message = "Tên bệnh nhân tối đa 100 ký tự")
    String name;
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
