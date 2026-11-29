package n.m.com.br.Yurei_run.controller;

import jakarta.validation.Valid;
import n.m.com.br.Yurei_run.model.Skin;
import n.m.com.br.Yurei_run.service.SkinService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Optional;

@Controller
@RequestMapping("/skins")
public class SkinWebController {

    private final SkinService skinService;

    public SkinWebController(SkinService skinService) {
        this.skinService = skinService;
    }

    @GetMapping
    public String listar(Model model) {
        model.addAttribute("skins", skinService.listar());
        return "skins/lista";
    }

    @GetMapping("/nova")
    public String nova(Model model) {
        model.addAttribute("skin", new Skin());
        return "skins/form";
    }

    @GetMapping("/{id}/editar")
    public String editar(@PathVariable Long id, Model model, RedirectAttributes ra) {
        Optional<Skin> skin = skinService.buscarPorId(id);
        if (skin.isEmpty()) {
            ra.addFlashAttribute("mensagem", "Skin não encontrada.");
            return "redirect:/skins";
        }
        model.addAttribute("skin", skin.get());
        return "skins/form";
    }

    @PostMapping
    public String salvar(@Valid @ModelAttribute("skin") Skin skin,
                         BindingResult result,
                         RedirectAttributes ra) {
        if (result.hasErrors()) {
            return "skins/form";
        }

        try {
            skinService.salvar(skin);
            ra.addFlashAttribute("mensagem", "Skin salva!");
            return "redirect:/skins";
        } catch (IllegalArgumentException e) {
            result.rejectValue("nome", "duplicado", e.getMessage());
            return "skins/form";
        }
    }

    @PostMapping("/{id}/excluir")
    public String excluir(@PathVariable Long id, RedirectAttributes ra) {
        boolean excluida = skinService.excluir(id);
        ra.addFlashAttribute("mensagem", excluida ? "Skin excluída!" : "Skin não encontrada.");
        return "redirect:/skins";
    }
}
