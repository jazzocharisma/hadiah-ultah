extends Node

var place := ""                       # tempat yang sedang dimasuki
var return_position := Vector3.ZERO   # posisi muncul saat kembali ke desa
var visited: Array[String] = []
var gate_open := false
