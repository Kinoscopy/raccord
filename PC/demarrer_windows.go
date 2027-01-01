// Interface graphique Windows. Aucune commande shell, argument ou chemin fourni par l'utilisateur.
package main

import (
	"runtime"
	"syscall"
	"unsafe"
)

func main() {
	runtime.LockOSThread()
	defer runtime.UnlockOSThread()
	err := lancer(func(url string) bool {
		action, _ := syscall.UTF16PtrFromString("open")
		address, _ := syscall.UTF16PtrFromString(url)
		fn := syscall.NewLazyDLL("shell32.dll").NewProc("ShellExecuteW")
		code, _, _ := fn.Call(0, uintptr(unsafe.Pointer(action)), uintptr(unsafe.Pointer(address)), 0, 0, 1)
		runtime.KeepAlive(action)
		runtime.KeepAlive(address)
		return int32(code) > 32
	})
	if err != nil {
		msg, _ := syscall.UTF16PtrFromString(err.Error())
		title, _ := syscall.UTF16PtrFromString("Raccord 1.4.0")
		syscall.NewLazyDLL("user32.dll").NewProc("MessageBoxW").Call(0, uintptr(unsafe.Pointer(msg)), uintptr(unsafe.Pointer(title)), 0x10)
		runtime.KeepAlive(msg)
		runtime.KeepAlive(title)
	}
}
