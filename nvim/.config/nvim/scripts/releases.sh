# shellcheck shell=bash
# Sourced by install.sh. Version, URL and SHA-256 move together. The two
# digests in each release are for Linux x86_64 and aarch64, respectively.
release() {
	local name=$1 arch=$2 machine=$2 cpu=x64 go_cpu=amd64 github=https://github.com
	if [[ $arch == aarch64 ]]; then machine=arm64; cpu=arm64; go_cpu=arm64; fi
	case $name in
		nvim)
			archive nvim-v0.13.0 bin/nvim "$github/neovim/neovim/releases/download/v0.13.0/nvim-linux-$machine.tar.gz" \
				c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0 \
				2b7008f7f7dbf794b5d9e9a21422d629b4e46df98954b67eca1e0700c21f98b8 ;;
		tree-sitter)
			archive tree-sitter-0.27.2 tree-sitter "$github/tree-sitter/tree-sitter/releases/download/v0.27.2/tree-sitter-linux-$cpu.gz" \
				7ed56d152c52437397b9fcaa43cf341f49933cecc1ca291843f0d347c6e2cb3a \
				34fcc5c4fa7bdd2058a2a45a03b6eb9a49b03a93b6d52ec750f99b1516d98d33 ;;
		node)
			archive node-v22.24.0 bin/node "https://nodejs.org/dist/v22.24.0/node-v22.24.0-linux-$cpu.tar.xz" \
				d97f6cf3dcda8aac8401ffc168b0e6b6debb387a10816752e40e4bc88de33fa2 \
				2c80687029b236cb3db838be270e061391b6cee0bf32ac9aa303a3f15c405152 ;;
		jdtls)
			archive jdtls-1.65.0 bin/jdtls 'https://download.eclipse.org/jdtls/snapshots/jdt-language-server-1.65.0-202612181942.tar.gz' \
				29becc8e0402581c1053f12b0edcfed51c941532dd60cebfd47987448f441a88 ;;
		lazygit)
			archive lazygit-0.68.0 lazygit "$github/jesseduffield/lazygit/releases/download/v0.68.0/lazygit_0.68.0_linux_$machine.tar.gz" \
				a6d8b2b1e193f5a51cd69d7f33009d38842e57740a38099deb0a2865cd7c58a4 \
				13b33efd07da18bb72728c794aafbcd5a5f6dd21ad427a235e4edf161660ccce ;;
		clice)
			archive clice-1.2.0 bin/clice "$github/clice-io/clice/releases/download/v1.2.0/clice-1.2.0.$arch-unknown-linux-musl.tar.gz" \
				4b1963ab4ed1cf976142d271a03d566805ccae3c97b6a52bc76eea8d1f84708d \
				996d11f3932367ee2dfe24797170e298bad9d220d4b39958d2b18b964b1634ed ;;
		rg)
			archive ripgrep-16.0.0 rg "$github/BurntSushi/ripgrep/releases/download/16.0.0/ripgrep-16.0.0-$arch-unknown-linux-musl.tar.gz" \
				54268ab4643c00a290a29b0086066d64b3f56236dd805ec64629a86f9bd29fd0 \
				374f1886be881e8e8683d7107278f7af1b6017fda75eb97de71f5783f42b0110 ;;
		fd)
			archive fd-10.5.2 fd "$github/sharkdp/fd/releases/download/v10.5.2/fd-v10.5.2-$arch-unknown-linux-musl.tar.gz" \
				7e2d07fa2b8807642aaec67b7e2972a9fbe4db26fcb340a7372392db42b26694 \
				63ea52cb31586e6d98efa2f06d73d542f16c7d0c4af0f07b579aaf9714cf907a ;;
		zoxide)
			archive zoxide-0.11.0 zoxide "$github/ajeetdsouza/zoxide/releases/download/v0.11.0/zoxide-0.11.0-$arch-unknown-linux-musl.tar.gz" \
				566b8401ac2bf1bb8e3c7f823fc7061624b86ad330862ba99bcebd478dce19b0 \
				e45793bd38b9ef8aedfda080180a8e34a34ff09a66b0c01f4c610d7ef0ee1bf5 ;;
		go)
			archive go-1.27.5 bin/go "https://go.dev/dl/go1.27.5.linux-$go_cpu.tar.gz" \
				174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91 \
				6646f0fca41f88090aef3ebbfc2b93a80b33c329f16f8a140302809eea0ebbdb ;;
		java)
			[[ $arch != aarch64 ]] || cpu=aarch64
			archive temurin-21.0.13.1 bin/java "$github/adoptium/temurin21-binaries/releases/download/jdk-21.0.13.1%2B2/OpenJDK21U-jdk_${cpu}_linux_hotspot_21.0.13.1_2.tar.gz" \
				bb8a93f9ae6e7a693b2b721e85dbeff26ae1a77447985a8d7afcdd9c7cf6222e \
				8c72816a6b308842d5ed1f13e5826b69c567da4784f7238d7e800efa71fe54b1 ;;
		*) die "未知工具：$name" ;;
	esac
}
