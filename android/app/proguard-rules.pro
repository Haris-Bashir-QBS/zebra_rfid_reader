## Prevent R8 from removing @SerializedName fields (for Gson)
#-keepclassmembers,allowobfuscation class * {
#    @com.google.gson.annotations.SerializedName <fields>;
#}
